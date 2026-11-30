local M = {}

-- Truncate to `max` characters (not bytes), so multibyte text is never cut mid-character.
function M.truncate(s, max)
    local len = utf8.len(s)
    if not len then
        -- invalid UTF-8: fall back to bytes rather than failing
        return #s <= max and s or (s:sub(1, max - 1) .. "…")
    end
    if len <= max then
        return s
    end
    return s:sub(1, utf8.offset(s, max) - 1) .. "…"
end

-- 12-hour clock time without a leading zero: "9:05 AM" (now, if no time is given).
function M.clock(epoch)
    return (os.date("%I:%M %p", epoch or os.time()):gsub("^0", ""))
end

function M.trim(s)
    return (s:gsub("^%s+", ""):gsub("%s+$", ""))
end

-- Plain-text split, so separators never need escaping.
function M.split(s, sep)
    local parts, from = {}, 1
    while true do
        local a, b = s:find(sep, from, true)
        if not a then
            parts[#parts + 1] = s:sub(from)
            return parts
        end
        parts[#parts + 1] = s:sub(from, a - 1)
        from = b + 1
    end
end

return M
