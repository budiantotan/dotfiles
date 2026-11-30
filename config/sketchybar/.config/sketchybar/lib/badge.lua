-- Dock badge of a running app, read through lsappinfo, and an item that shows it.
-- No permission is needed. The app only has a badge if it is enabled for that app in
-- System Settings > Notifications.
local shell = require("lib.shell")
local text = require("lib.text")
local tokens = require("theme.tokens")
local widget = require("lib.widget")

local M = {}

-- `{ "label"="3" }` while the app is running with a badge, `[ NULL ]` without one.
-- The badge is usually a number; Slack shows a dot for unread channels without mentions.
local function command(app)
    local name = shell.quote(app)
    return "pgrep -x " .. name .. " >/dev/null || { echo off; exit 0; }; " ..
               "lsappinfo info -only StatusLabel " .. name .. " | " ..
               [[sed -n 's/.*"label"="\([^"]*\)".*/\1/p']] .. "; echo ok"
end

-- Output of `command`: "off" when the app is not running, otherwise the badge text
-- (possibly empty) followed by "ok". Returns running, badge.
function M.parse(out)
    if out:find("^off") then
        return false, ""
    end
    return true, text.trim(out:match("^(.-)ok") or "")
end

-- cb(running, badge) for the app named `app` (as shown in the Dock).
function M.read(app, cb)
    shell.run(command(app), function(out)
        cb(M.parse(out))
    end)
end

-- Add a right-hand item showing the badge of `opts.app`. It is hidden while the app is not
-- running or has no badge, and clicking it opens the app.
--   opts.name      item name
--   opts.app       app name, as shown in the Dock
--   opts.icon      icon properties (string, font)
--   opts.interval  seconds between reads (default tokens.interval.normal)
--   opts.events    events that trigger a read (default widget.REFRESH)
function M.add(opts)
    -- `updates = true`: the item is hidden most of the time, and a hidden item gets no timer
    -- events by default, so it would never notice a new badge.
    local item = sbar.add("item", opts.name, {
        position = "right",
        update_freq = opts.interval or tokens.interval.normal,
        updates = true,
        drawing = false,
        icon = {
            string = opts.icon.string,
            font = opts.icon.font,
            color = tokens.color.fg.accent
        },
        label = {string = ""}
    })

    local function update()
        M.read(opts.app, function(running, badge)
            if running and badge ~= "" and badge ~= "0" then
                widget.set(item, {drawing = true, label = {string = badge}})
            else
                widget.set(item, {drawing = false})
            end
        end)
    end

    item:subscribe("mouse.clicked", function()
        sbar.exec("open -a " .. shell.quote(opts.app))
    end)
    widget.poll(item, update, opts.events)
    return item
end

return M
