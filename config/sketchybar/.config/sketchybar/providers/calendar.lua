-- Today's calendar events (Calendar.app, through icalBuddy) and video-call links.
-- The parsing is pure, so it can be tested without SketchyBar: see tests/run.lua.
local shell = require("lib.shell")
local text = require("lib.text")

local M = {}

local DEFAULT_LENGTH = 60 * 60 -- seconds, when an event has no end time
local FETCH_LIMIT = 40

-- Events are split on EVENT_SEP (the bullet) and properties inside one event on
-- PROP_SEP. icalBuddy reads the first and last character of -ps as delimiters,
-- so "|~~|" yields the separator "~~". Notes may hold newlines: flattened by -nnr.
M.EVENT_SEP = "!!EVT!!"
M.PROP_SEP = "~~"

-- The title is always the first property, then the date and time.
local CMD = table.concat({
    "icalBuddy", "-nc", "-nrd", "-npn", "-ea", "-nnr", "' '",
    "-b", "'" .. M.EVENT_SEP .. "'",
    "-iep", "'title,datetime,url,location,notes'",
    "-po", "'title,datetime,url,location,notes'",
    "-ps", "'|" .. M.PROP_SEP .. "|'",
    "-df", "'%Y-%m-%d'", "-tf", "'%H:%M'",
    "-li", FETCH_LIMIT,
    "eventsFrom:today", "to:today"
}, " ") .. " 2>&1"

---- video links -----------------------------------------------------------

-- A link counts only when its host is exactly one of these domains or a subdomain.
local VIDEO_DOMAINS = {
    "zoom.us",
    "zoomgov.com",
    "meet.google.com",
    "teams.microsoft.com",
    "teams.live.com",
    "webex.com"
}

local function video_host(host)
    host = host:lower()
    for _, domain in ipairs(VIDEO_DOMAINS) do
        if host == domain or host:sub(-(#domain + 1)) == "." .. domain then
            return true
        end
    end
    return false
end

-- The first https link in `body` that points at a video-call host, or nil.
-- The authority must be a plain host with an optional port: credentials
-- ("zoom.us@evil.example") and backslashes ("evil.example\\.zoom.us", which browsers read as
-- a path separator) are rejected.
function M.video_url(body)
    for url in body:gmatch("https://[^%s<>\"'|~]+") do
        local authority = url:match("^https://([^/%?#]*)")
        local host = authority and authority:gsub(":%d+$", "")
        if host and host:match("^[%w%.%-]+$") and video_host(host) then
            return (url:gsub("[%.,;:)%]]+$", ""))
        end
    end
end

---- parsing ---------------------------------------------------------------

local function to_time(y, mo, d, h, mi)
    return os.time({year = y, month = mo, day = d, hour = h, min = mi, sec = 0})
end

-- A date-and-time property: "2026-11-30 at 21:48 - 22:30", or just "21:48 - 22:30"
-- (icalBuddy drops an implied date), or "... - 2026-12-01 at 09:00" across days.
-- Anchored, so ordinary text such as a title is never mistaken for one.
-- Returns start, stop epochs; stop falls back to DEFAULT_LENGTH after the start.
function M.parse_when(part)
    local y, mo, d, h, mi, rest = part:match("^%s*(%d%d%d%d)%-(%d%d)%-(%d%d)%D+(%d%d):(%d%d)(.*)$")
    if not y then
        h, mi, rest = part:match("^%s*(%d%d):(%d%d)(.*)$")
        if not h then
            return nil
        end
        local today = os.date("*t")
        y, mo, d = today.year, today.month, today.day
    end
    local start = to_time(y, mo, d, h, mi)

    local y2, mo2, d2, h2, mi2 = rest:match("^%D*(%d%d%d%d)%-(%d%d)%-(%d%d)%D+(%d%d):(%d%d)")
    if y2 then
        return start, to_time(y2, mo2, d2, h2, mi2)
    end
    h2, mi2 = rest:match("^%D*(%d%d):(%d%d)")
    if h2 then
        local stop = to_time(y, mo, d, h2, mi2)
        if stop < start then
            stop = stop + 24 * 3600 -- ends after midnight
        end
        return start, stop
    end
    return start, start + DEFAULT_LENGTH
end

-- icalBuddy output -> list of { start, stop, title, url }, sorted by start.
function M.parse(out)
    local list = {}
    local chunks = text.split(tostring(out), M.EVENT_SEP)
    for n = 2, #chunks do -- chunk 1 is whatever precedes the first bullet
        local chunk = chunks[n]
        local parts = text.split(chunk, M.PROP_SEP)
        local title = text.trim(parts[1] or "")
        local start, stop
        for i = 2, #parts do
            start, stop = M.parse_when(parts[i])
            if start then
                break
            end
        end
        if start then
            list[#list + 1] = {
                start = start,
                stop = stop,
                title = title ~= "" and title or "(No title)",
                url = M.video_url(chunk)
            }
        end
    end
    table.sort(list, function(a, b)
        return a.start < b.start
    end)
    return list
end

---- fetching --------------------------------------------------------------

-- cb(events, problem). `problem` is nil on success, else "access" (calendar
-- permission denied or no calendars), "missing" (icalBuddy not installed) or "error".
function M.fetch(cb)
    shell.run(CMD, function(out, ok, exit_code)
        if exit_code == 127 then -- the shell could not find icalBuddy
            return cb({}, "missing")
        end
        if out:match("^%s*error:") then
            return cb({}, "access")
        end
        if not ok then
            return cb({}, "error")
        end
        cb(M.parse(out), nil)
    end)
end

return M
