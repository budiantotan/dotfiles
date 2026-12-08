-- Workspace pills: the active workspace is a filled accent pill and workspaces
-- with windows show the icons of their apps. Empty inactive workspaces are hidden.
-- Clicking a pill switches to that workspace.
-- A warning pill is added when OmniWM cannot be queried; the last good pills stay.
local app_icons = require("theme.app_icons")
local icons = require("theme.icons")
local tokens = require("theme.tokens")
local widget = require("lib.widget")
local wm = require("providers.omniwm")

-- Looked up once: it spawns a shell, which must not happen inside an event handler
local AVAILABLE = wm.available()

local COUNT = 10
local MAX_ICONS = 6
local STALE_AFTER = 10 -- seconds before a refresh that never answered is abandoned
local FAILURES_BEFORE_WARNING = 2

local color = tokens.color

local STYLE = {
    active = {bg = color.surface.active, fg = color.fg.on_accent},
    occupied = {bg = color.surface.pill, fg = color.fg.primary},
    empty = {bg = color.surface.pill, fg = color.fg.disabled}
}

-- Receives every refresh trigger. It is always drawn (zero width, invisible): a hidden
-- item gets no events, and the first workspace pill is hidden whenever it is empty.
local driver = sbar.add("item", "omniwm.driver", {
    position = "left",
    updates = true,
    update_freq = tokens.interval.normal, -- safety net in case the push watcher dies
    width = 0,
    padding_left = 0,
    padding_right = 0,
    icon = {drawing = false},
    label = {drawing = false},
    background = {drawing = false}
})

local problem = sbar.add("item", "omniwm.status", {
    position = "left",
    drawing = false,
    icon = {
        string = icons.warn,
        color = color.status.warn
    },
    label = {string = "OmniWM"}
})

-- slots[i] = { item = <sbar item>, sig = string describing what is drawn }
local slots = {}

for i = 1, COUNT do
    local name = tostring(i)
    slots[i] = {
        sig = "",
        item = sbar.add("item", "space." .. name, {
            position = "left",
            drawing = false,
            icon = {
                string = name,
                font = tokens.font.numeric,
                padding_left = tokens.spacing.md,
                padding_right = tokens.spacing.lg
            },
            label = {
                drawing = false,
                font = tokens.font.app_icon,
                padding_left = 0,
                padding_right = tokens.spacing.md
            }
        })
    }
end

-- Icon strip (":safari::slack:"), deduplicated, in window order
local function icon_strip(apps)
    local seen, parts = {}, {}
    for _, app in ipairs(apps) do
        if not seen[app] and #parts < MAX_ICONS then
            seen[app] = true
            parts[#parts + 1] = app_icons[app] or app_icons["Default"]
        end
    end
    return table.concat(parts)
end

local failures = 0

local function apply(state, ok)
    if not ok then
        -- Keep the last good pills; only warn once it keeps failing
        failures = failures + 1
        if failures >= FAILURES_BEFORE_WARNING then
            widget.set(problem, {drawing = true, label = {string = AVAILABLE and "OmniWM unreachable" or "omniwmctl missing"}})
        end
        return
    end
    failures = 0
    widget.set(problem, {drawing = false})

    local changed = {}
    for i, slot in ipairs(slots) do
        local ws = state[tostring(i)]
        local kind = ws and (ws.current and "active" or (ws.occupied and "occupied" or "empty")) or "empty"
        local strip = ws and icon_strip(ws.apps) or ""
        local sig = kind .. "|" .. strip
        if sig ~= slot.sig then
            slot.sig = sig
            changed[#changed + 1] = {slot = slot, kind = kind, strip = strip}
        end
    end

    if #changed > 0 then
        sbar.animate(tokens.motion.curve, tokens.motion.fast, function()
            for _, c in ipairs(changed) do
                local style = STYLE[c.kind]
                c.slot.item:set({
                    drawing = c.kind ~= "empty",
                    icon = {color = style.fg},
                    label = {drawing = c.strip ~= "", string = c.strip, color = style.fg},
                    background = {color = style.bg}
                })
            end
        end)
    end
end

-- Queries are async: coalesce triggers that arrive mid-query into one rerun, and give
-- up on a query that never answered so one hang cannot block every later refresh.
local in_flight, started, pending = false, 0, false

local function refresh()
    if in_flight and os.time() - started < STALE_AFTER then
        pending = true
        return
    end
    in_flight, started = true, os.time()
    wm.query(function(state, ok)
        in_flight = false
        local applied, err = pcall(apply, state, ok)
        if not applied then
            print("[omniwm] " .. tostring(err))
        end
        if pending then
            pending = false
            refresh()
        end
    end)
end

-- Click a pill to switch to its workspace; refresh right after for instant feedback
-- (subscribed here, below refresh, so the handler can call it).
for i, slot in ipairs(slots) do
    local name = tostring(i)
    slot.item:subscribe("mouse.clicked", function()
        wm.switch(name, refresh)
    end)
end

sbar.add("event", wm.event)
if AVAILABLE then
    wm.start()
end
driver:subscribe({wm.event, "routine", "system_woke", "forced"}, refresh)
refresh()
