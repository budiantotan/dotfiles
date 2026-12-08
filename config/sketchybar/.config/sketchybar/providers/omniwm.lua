-- OmniWM backend: workspace state and a push watcher.
local shell = require("lib.shell")
local watcher = require("lib.watcher")

-- The watch script sits next to this file
local WATCH_SCRIPT = (debug.getinfo(1, "S").source:gsub("^@", ""):match("^(.*)/[^/]*$") or ".") .. "/omniwm_watch.sh"

local M = {}

M.event = "omniwm_workspace_changed"

-- omniwmctl and jq must both be installed.
function M.available()
    return os.execute("command -v omniwmctl >/dev/null 2>&1 && command -v jq >/dev/null 2>&1") == true
end

-- (Re)start the watcher.
function M.start()
    watcher.start("omniwm_watch", "sh " .. shell.quote(WATCH_SCRIPT), "omniwm")
end

-- Tab-separated lines: "W name count isCurrent" per workspace, then "A workspace app" per
-- window. isCurrent is the workspace on screen; isFocused would only track the one holding
-- the focused window, which lags when switching to an empty workspace. Workspace and app
-- may be plain strings or objects depending on the OmniWM version, so both are handled.
local NAME = [[(if type == "object" then (.rawName // .name // .id // "") else . end)]]
local QUERY = "{ omniwmctl query workspaces --json | jq -r " ..
                  [['(.result.payload.workspaces // [])[] | ["W", .rawName, .counts.total, .isCurrent] | @tsv'; ]] ..
                  "omniwmctl query windows --json | jq -r " ..
                  [['(.result.payload.windows // [])[] | select(.isScratchpad != true) | ]] ..
                  [[["A", (.workspace | ]] .. NAME .. [[), (.app | ]] .. NAME .. [[)] | @tsv'; }]] ..
                  " 2>/dev/null"

-- Focus workspace `name` on whichever monitor holds it. Async; cb() runs when the
-- command has finished (the push watcher also reports the change).
function M.switch(name, cb)
    shell.run("omniwmctl command switch-workspace anywhere " .. shell.quote(name) .. " >/dev/null 2>&1", function()
        if cb then
            cb()
        end
    end)
end

-- cb(state, ok) with state[name] = { occupied = bool, current = bool, apps = { "Safari", ... } }.
-- ok is false when the query returned nothing (WM restarting, IPC off, ...).
function M.query(cb)
    shell.run(QUERY, function(out)
        local state = {}
        for line in out:gmatch("[^\r\n]+") do
            local kind, a, b, c = line:match("^(%u)\t([^\t]*)\t([^\t]*)\t?([^\t]*)$")
            if kind == "W" then
                state[a] = {occupied = (tonumber(b) or 0) > 0, current = c == "true", apps = {}}
            elseif kind == "A" and state[a] and b ~= "" then
                local apps = state[a].apps
                apps[#apps + 1] = b
            end
        end
        cb(state, next(state) ~= nil)
    end)
end

return M
