-- Which meeting to show, and when. Pure functions of (events, problem, now), so they can
-- be tested without SketchyBar. Events are { start, stop, title, url } sorted by start.
local M = {}

M.FLASH_WITHIN = 5 * 60 -- seconds before a start
M.PAST_WITHIN = 60 * 60 -- the popup also lists meetings that ended within this

-- The meeting in progress (earliest start wins), or nil.
function M.current(events, now)
    for _, e in ipairs(events) do
        if e.start <= now and now < e.stop then
            return e
        end
    end
end

-- The first meeting still to start, or nil.
function M.upcoming(events, now)
    for _, e in ipairs(events) do
        if e.start > now then
            return e
        end
    end
end

-- Meetings not over yet, plus those that ended within PAST_WITHIN.
function M.listed(events, now)
    local cutoff = now - M.PAST_WITHIN
    local list = {}
    for _, e in ipairs(events) do
        if e.stop > cutoff then
            list[#list + 1] = e
        end
    end
    return list
end

-- "past", "now" or "upcoming".
function M.status(e, now)
    if e.stop <= now then
        return "past"
    elseif e.start <= now then
        return "now"
    end
    return "upcoming"
end

-- What the bar item should show. Returns one of:
--   { kind = "hidden" }
--   { kind = "problem", problem = <key> }
--   { kind = "current", event = e }
--   { kind = "upcoming", event = e, minutes = n, flashing = bool, lit = bool }
-- `lit` alternates every second, so the flash phase depends only on `now`.
function M.state(events, problem, now)
    if problem then
        return {kind = "problem", problem = problem}
    end

    local current = M.current(events, now)
    if current then
        return {kind = "current", event = current}
    end

    local e = M.upcoming(events, now)
    if not e then
        return {kind = "hidden"}
    end

    local remaining = e.start - now
    return {
        kind = "upcoming",
        event = e,
        minutes = math.ceil(remaining / 60),
        flashing = remaining < M.FLASH_WITHIN,
        lit = now % 2 == 0
    }
end

return M
