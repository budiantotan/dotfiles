-- Plain-Lua tests for the parts that need no SketchyBar:  lua tests/run.lua
local root = (arg and arg[0] or ""):match("^(.-)/?tests/[^/]*$") or "."
package.path = (root == "" and "." or root) .. "/?.lua;" .. package.path

local badge = require("lib.badge")
local calendar = require("providers.calendar")
local schedule = require("lib.schedule")
local shell = require("lib.shell")
local text = require("lib.text")

local failures = 0

local function check(name, ok, detail)
    if ok then
        print("ok   " .. name)
    else
        failures = failures + 1
        print("FAIL " .. name .. (detail and (": " .. tostring(detail)) or ""))
    end
end

local E, P = calendar.EVENT_SEP, calendar.PROP_SEP

---- parsing

do
    -- a title that contains a time must stay a title
    local list = calendar.parse(E .. "Standup 10:30 sync" .. P .. "2026-12-01 at 09:00 - 09:30")
    check("title containing a time", #list == 1 and list[1].title == "Standup 10:30 sync", list[1] and list[1].title)
    check("start comes from the datetime", list[1] and os.date("%H:%M", list[1].start) == "09:00")
    check("stop comes from the datetime", list[1] and os.date("%H:%M", list[1].stop) == "09:30")
end

do
    local list = calendar.parse(E .. "Prev" .. P .. "13:00 - 14:00")
    check("date-less time uses today", #list == 1 and os.date("%Y-%m-%d", list[1].start) == os.date("%Y-%m-%d"))
end

do
    local list = calendar.parse(E .. "Late" .. P .. "2026-12-01 at 23:30 - 00:15")
    check("ends after midnight", #list == 1 and list[1].stop > list[1].start, list[1] and list[1].stop - list[1].start)
end

do
    local list = calendar.parse(E .. "Offsite" .. P .. "2026-12-01 at 22:00 - 2026-12-02 at 01:00")
    check("end on another day", #list == 1 and os.date("%d %H:%M", list[1].stop) == "02 01:00")
end

do
    local list = calendar.parse(E .. "Bare" .. P .. "2026-12-01 at 12:00")
    check("no end time defaults to an hour", #list == 1 and list[1].stop - list[1].start == 3600)
end

do
    local list = calendar.parse(E .. "B" .. P .. "2026-12-01 at 11:00 - 12:00\n" .. E .. "A" .. P .. "2026-12-01 at 09:00 - 10:00")
    check("sorted by start", #list == 2 and list[1].title == "A" and list[2].title == "B")
end

check("no events", #calendar.parse("") == 0)
check("event without a time is skipped", #calendar.parse(E .. "Only a title") == 0)
check("empty title", calendar.parse(E .. P .. "2026-12-01 at 09:00 - 10:00")[1].title == "(No title)")

---- video links

local function url(body)
    return calendar.video_url(body)
end

check("zoom", url("join https://us02web.zoom.us/j/123?pwd=a.") == "https://us02web.zoom.us/j/123?pwd=a")
check("google meet in brackets", url("<https://meet.google.com/abc-defg-hij>, ok") == "https://meet.google.com/abc-defg-hij")
check("teams link containing @", url("https://teams.microsoft.com/l/meetup-join/19%3ameeting_x@thread.v2/0") ~= nil)
check("lookalike host is rejected", url("https://evilzoom.us/j/1") == nil)
check("suffix trick is rejected", url("https://zoom.us.evil.example/j/1") == nil)
check("credentials in the authority are rejected", url("https://zoom.us@evil.example/j/1") == nil)
check("backslash in the authority is rejected", url([[https://evil.example\.zoom.us/j/1]]) == nil)
check("port is allowed", url("https://zoom.us:443/j/1") ~= nil)
check("plain http is rejected", url("http://zoom.us/j/1") == nil)
check("first valid link wins", url("https://evil.example/x https://meet.google.com/a-b-c") == "https://meet.google.com/a-b-c")
check("no link", url("Room 4, bring a laptop") == nil)

---- shell quoting

check("quote plain", shell.quote("abc") == "'abc'")
check("quote single quote", shell.quote("a'b") == "'a'\\''b'")

do
    -- round-trip through a real shell: whatever goes in must come out untouched
    local nasty = "https://x.example/a'b;$(touch /tmp/never)\"c d"
    local pipe = io.popen("printf %s " .. shell.quote(nasty))
    local out = pipe:read("*a")
    pipe:close()
    check("quote survives a real shell", out == nasty, out)
end

---- text helpers

check("truncate short", text.truncate("abc", 5) == "abc")
check("truncate long", text.truncate("abcdef", 4) == "abc…")
check("truncate multibyte", text.truncate("日本語テスト", 3) == "日本…")
check("truncate invalid utf8 does not fail", type(text.truncate("\xff\xfeabcdef", 4)) == "string")
check("split", #text.split("a~~b~~c", "~~") == 3)

---- schedule (what the meeting item shows)

do
    local now = os.time({year = 2026, month = 12, day = 1, hour = 12, min = 0, sec = 0})
    local function at(minutes)
        return now + minutes * 60
    end
    local function ev(title, from, to)
        return {title = title, start = at(from), stop = at(to)}
    end

    local early, going, soon, later = ev("early", -120, -90), ev("going", -10, 20), ev("soon", 3, 40), ev("later", 180, 240)
    local all = {early, going, soon, later}

    check("current picks the meeting in progress", schedule.current(all, now) == going)
    check("current is nil between meetings", schedule.current({early, later}, now) == nil)
    check("upcoming picks the next start", schedule.upcoming(all, now) == soon)
    check("upcoming is nil after the last", schedule.upcoming({early}, now) == nil)

    local listed = schedule.listed(all, now)
    check("listed drops meetings that ended over an hour ago", #listed == 3 and listed[1] == going, #listed)
    check("listed keeps one that ended 30 min ago", #schedule.listed({ev("recent", -60, -30)}, now) == 1)
    check("listed drops one that ended 61 min ago", #schedule.listed({ev("old", -120, -61)}, now) == 0)

    check("status past", schedule.status(early, now) == "past")
    check("status now", schedule.status(going, now) == "now")
    check("status upcoming", schedule.status(later, now) == "upcoming")

    check("state hidden when nothing is left", schedule.state({early}, nil, now).kind == "hidden")
    check("state hidden with no events", schedule.state({}, nil, now).kind == "hidden")
    check("state problem wins", schedule.state(all, "access", now).kind == "problem")
    check("state current wins over upcoming", schedule.state(all, nil, now).kind == "current")

    local flashing = schedule.state({soon}, nil, now)
    check("state flashes inside five minutes", flashing.kind == "upcoming" and flashing.flashing and flashing.minutes == 3)
    local calm = schedule.state({later}, nil, now)
    check("state does not flash far ahead", calm.kind == "upcoming" and not calm.flashing and calm.minutes == 180)
    check("flash phase alternates each second", schedule.state({soon}, nil, now).lit ~= schedule.state({soon}, nil, now + 1).lit)
    check("exactly five minutes does not flash", not schedule.state({ev("edge", 5, 30)}, nil, now).flashing)
end

---- Dock badge

do
    local running, count = badge.parse("3\nok\n")
    check("badge with a count", running and count == "3", count)
    running, count = badge.parse("\nok\n")
    check("running without a badge", running and count == "", count)
    running, count = badge.parse("•\nok\n")
    check("dot badge", running and count == "•", count)
    running, count = badge.parse("1,234\nok\n")
    check("badge keeps its text", running and count == "1,234", count)
    running, count = badge.parse("off\n")
    check("app not running", not running and count == "", count)
    check("empty output counts as running without a badge", select(1, badge.parse("")) == true)
end

---- 12-hour clock

check("clock morning", text.clock(os.time({year = 2026, month = 12, day = 1, hour = 9, min = 5})) == "9:05 AM")
check("clock afternoon", text.clock(os.time({year = 2026, month = 12, day = 1, hour = 21, min = 48})) == "9:48 PM")
check("clock midnight", text.clock(os.time({year = 2026, month = 12, day = 1, hour = 0, min = 45})) == "12:45 AM")
check("clock noon", text.clock(os.time({year = 2026, month = 12, day = 1, hour = 12, min = 0})) == "12:00 PM")

if failures > 0 then
    print(failures .. " failed")
    os.exit(1)
end
print("all passed")
