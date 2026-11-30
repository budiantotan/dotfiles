-- Shared plumbing for polled items.
local M = {}

M.REFRESH = {"routine", "forced", "system_woke"}

-- Run `update` now and again on `events` (default: M.REFRESH).
function M.poll(item, update, events)
    item:subscribe(events or M.REFRESH, update)
    update()
end

-- Stable string form of a property table (keys sorted), used to spot repeats.
local function signature(value)
    if type(value) ~= "table" then
        return tostring(value)
    end
    local keys = {}
    for key in pairs(value) do
        keys[#keys + 1] = key
    end
    table.sort(keys, function(a, b)
        return tostring(a) < tostring(b)
    end)
    local parts = {}
    for _, key in ipairs(keys) do
        parts[#parts + 1] = tostring(key) .. "=" .. signature(value[key])
    end
    return "{" .. table.concat(parts, ",") .. "}"
end

local last = {} -- item name -> signature of what was last sent

-- item:set that skips the message when it would repeat the previous one.
-- Only for items whose state is changed through this function.
function M.set(item, props)
    local sig = signature(props)
    if last[item.name] == sig then
        return
    end
    last[item.name] = sig
    item:set(props)
end

return M
