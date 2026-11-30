local shell = require("lib.shell")

local M = {}

-- Pidfiles live in the user's state directory, not in the shared /tmp.
local function pidfile_for(name)
    local dir = (os.getenv("XDG_STATE_HOME") or ((os.getenv("HOME") or "") .. "/.local/state")) .. "/sketchybar"
    os.execute("mkdir -p " .. shell.quote(dir))
    return dir .. "/" .. name .. ".pid"
end

-- Run `cmd` in the background as a singleton: a previous instance, found through
-- its pidfile and checked by command line against `match`, is stopped first.
function M.start(name, cmd, match)
    local pidfile = shell.quote(pidfile_for(name))
    os.execute(
        "pid=$(cat " .. pidfile .. " 2>/dev/null) && " ..
            "ps -p \"$pid\" -o command= 2>/dev/null | grep -qF -- " .. shell.quote(match) .. " && " ..
            "{ pkill -P \"$pid\"; kill \"$pid\"; }"
    )
    os.execute("(" .. cmd .. " >/dev/null 2>&1 & echo $! > " .. pidfile .. ")")
end

return M
