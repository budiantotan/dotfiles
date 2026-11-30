-- Meeting status from Calendar.app. The bar item shows today's meeting in progress
-- until it ends, otherwise the next one (flashing within 5 minutes of its start), and
-- is hidden when there is neither. Clicking opens a popup with the rest of today's
-- meetings plus those that ended within the last hour; clicking a row with a video
-- link joins the call. The popup closes when the mouse leaves it.
local calendar = require("providers.calendar")
local icons = require("theme.icons")
local schedule = require("lib.schedule")
local shell = require("lib.shell")
local text = require("lib.text")
local tokens = require("theme.tokens")
local widget = require("lib.widget")

local FETCH_EVERY = tokens.interval.minute -- minimum seconds between calendar reads
local FETCH_DUE = FETCH_EVERY - 5 -- timer ticks jitter, so allow a read slightly early
local FETCH_STALE = 20 -- seconds before a read that never answered is abandoned
local MAX_TITLE = 24 -- characters in the bar label
local MAX_ROWS = 10
local MIN_ROW_CHARS = 12 -- rows are never truncated below this many characters
local ROW_CHAR_MARGIN = 3 -- rows are narrower than the bar item (side padding), in a monospace font
local CLOSE_DELAY = 0.3 -- seconds the mouse may be away before the popup closes

local PRIVACY_SETTINGS = "x-apple.systempreferences:com.apple.preference.security?Privacy_Calendars"

local PROBLEM_TEXT = {
    access = "Calendar access needed",
    missing = "icalBuddy not found",
    error = "Calendar error"
}

local color = tokens.color

-- `updates = true`: this item hides itself when there is nothing to show, and a hidden
-- item gets no timer events by default, so it would never notice a meeting added later.
local meeting = sbar.add("item", "meeting", {
    position = "right",
    update_freq = tokens.interval.normal,
    updates = true,
    drawing = false,
    icon = {
        string = icons.meeting.calendar,
        color = color.fg.accent
    },
    label = {string = ""}
})

local events = {} -- sorted by start: { start, stop, title, url }
local problem -- nil, or a key of PROBLEM_TEXT
local last_fetch = 0
local fetching = false
local fetch_started = 0
local popup_open = false
local bar_chars = MAX_TITLE -- characters in the bar label, so popup rows can match its width

---- popup -----------------------------------------------------------------

local rows = {}
local hovered = {} -- which of the bar item / popup rows the mouse is over

local function close_popup()
    popup_open = false
    hovered = {}
    meeting:set({popup = {drawing = false}})
end

local function is_hovering()
    return next(hovered) ~= nil
end

-- Close shortly after the mouse leaves the item and every row; coming back cancels it.
-- One handler per event: `on_enter` / `on_exit` let the caller react without a second
-- subscription to the same event.
local function track_hover(item, on_enter, on_exit)
    item:subscribe("mouse.entered", function()
        hovered[item.name] = true
        if on_enter then
            on_enter()
        end
    end)
    item:subscribe("mouse.exited", function()
        hovered[item.name] = nil
        if on_exit then
            on_exit()
        end
        sbar.delay(CLOSE_DELAY, function()
            if popup_open and not is_hovering() then
                close_popup()
            end
        end)
    end)
end

-- Draw one row from its stored state; only what changed is sent.
local function render_row(row)
    local e = row.event
    if not e then
        widget.set(row.item, {drawing = false})
        return
    end
    local highlighted = row.url and hovered[row.item.name]
    widget.set(row.item, {
        drawing = true,
        icon = {
            string = e.url and icons.meeting.video or icons.meeting.plain,
            color = row.url and color.fg.accent or color.fg.disabled
        },
        label = {
            string = row.label,
            color = row.past and color.fg.disabled or color.fg.primary
        },
        background = {color = highlighted and color.surface.hover or color.transparent}
    })
end

for i = 1, MAX_ROWS do
    local row = {event = nil, url = nil, past = false, label = ""}
    row.item = sbar.add("item", "meeting.row." .. i, {
        position = "popup." .. meeting.name,
        drawing = false,
        padding_left = tokens.popup.padding,
        padding_right = tokens.popup.padding,
        background = {
            color = color.transparent,
            corner_radius = tokens.radius.md,
            height = tokens.height.row
        }
    })
    row.item:subscribe("mouse.clicked", function()
        -- Rows without a video link do nothing
        if row.url and row.url:match("^https://") then
            sbar.exec("open " .. shell.quote(row.url))
            close_popup()
        end
    end)
    -- Only rows that can be joined get a highlight
    local function redraw()
        render_row(row)
    end
    track_hover(row.item, redraw, redraw)
    rows[i] = row
end

local function row_chars()
    return math.max(bar_chars - ROW_CHAR_MARGIN, MIN_ROW_CHARS)
end

local function render_popup(now)
    local listed = schedule.listed(events, now)
    for i, row in ipairs(rows) do
        local e = listed[i]
        row.event = e
        if e then
            local status = schedule.status(e, now)
            row.past = status == "past"
            row.url = not row.past and e.url or nil
            local when = status == "now" and "now" or text.clock(e.start)
            row.label = text.truncate(when .. "  " .. e.title, row_chars())
        end
        render_row(row)
    end
end

-- Size the rows so the whole popup, side padding included, is as wide as the bar item.
-- Falls back to content width if the size is unknown.
local function match_bar_width()
    local info = meeting:query()
    local width
    for _, rect in pairs(type(info) == "table" and info.bounding_rects or {}) do
        width = rect.size and tonumber(rect.size[1])
        break
    end
    for _, row in ipairs(rows) do
        row.item:set({width = width and (width - 2 * tokens.popup.padding) or "dynamic"})
    end
end

local function open_popup()
    popup_open = true
    render_popup(os.time())
    match_bar_width()
    meeting:set({popup = {drawing = true}})
end

---- bar item --------------------------------------------------------------

-- Bar item properties for a schedule state (see lib/schedule.lua).
local function bar_props(state)
    local interval = tokens.interval
    if state.kind == "hidden" then
        return {drawing = false, update_freq = interval.normal}
    end

    local view = {
        drawing = true,
        update_freq = interval.normal,
        background = {color = color.surface.pill},
        icon = {color = color.fg.accent},
        label = {color = color.fg.primary}
    }

    if state.kind == "problem" then
        view.icon.color = color.status.warn
        view.label = {string = PROBLEM_TEXT[state.problem], color = color.status.warn}
    elseif state.kind == "current" then
        view.icon.color = color.status.ok
        view.label.string = text.truncate(state.event.title, MAX_TITLE) .. " · until " .. text.clock(state.event.stop)
    else
        local when = state.minutes < 60 and ("in " .. state.minutes .. "m") or text.clock(state.event.start)
        view.label.string = text.truncate(state.event.title, MAX_TITLE) .. " · " .. when
        if state.flashing then
            -- Flash the whole item: red pill with dark text, then back to normal
            view.update_freq = interval.flash
            if state.lit then
                view.background.color = color.status.crit
                view.icon.color = color.fg.on_accent
                view.label.color = color.fg.on_accent
            end
        end
    end
    return view
end

local function render()
    local view = bar_props(schedule.state(events, problem, os.time()))
    if view.label and view.label.string then
        bar_chars = utf8.len(view.label.string) or bar_chars
    end
    widget.set(meeting, view)
    if not view.drawing and popup_open then
        close_popup()
    end
end

-- Re-read the calendar; never two reads at once.
local function refresh()
    local now = os.time()
    if fetching and now - fetch_started < FETCH_STALE then
        return
    end
    fetching, fetch_started, last_fetch = true, now, now
    calendar.fetch(function(list, failure)
        fetching = false
        events, problem = list, failure
        render()
        if popup_open then
            render_popup(os.time())
        end
    end)
end

local function update()
    if os.time() - last_fetch >= FETCH_DUE then
        return refresh()
    end
    render()
    if popup_open then
        render_popup(os.time())
    end
end

meeting:subscribe("mouse.clicked", function()
    if popup_open then
        return close_popup()
    end
    if problem == "access" then
        return sbar.exec("open " .. shell.quote(PRIVACY_SETTINGS))
    elseif problem then
        return -- nothing to list: the bar label already says what is wrong
    end
    -- Show what we have right away, then refresh underneath
    open_popup()
    refresh()
end)
track_hover(meeting)

widget.poll(meeting, update)
