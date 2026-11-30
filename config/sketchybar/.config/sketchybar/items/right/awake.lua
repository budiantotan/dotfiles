local icons = require("theme.icons")
local shell = require("lib.shell")
local tokens = require("theme.tokens")
local widget = require("lib.widget")

-- Keep-awake toggle backed by `caffeinate -di`. Click to turn on / off.
local COLOR = {
    on = tokens.color.fg.accent,
    off = tokens.color.fg.disabled
}

-- Anchored so it matches our caffeinate only, never the shell running pgrep
local MATCH = [['^(/usr/bin/)?caffeinate -di$']]
local STATUS = "pgrep -f " .. MATCH .. " >/dev/null && echo on || echo off"
-- Single command: stop it if running, otherwise start one. Prints the new state.
local TOGGLE = "if pgrep -f " .. MATCH .. " >/dev/null; then pkill -f " .. MATCH .. "; echo off; " ..
                   "else (/usr/bin/caffeinate -di >/dev/null 2>&1 &); echo on; fi"

local awake = sbar.add("item", "awake", {
    position = "right",
    update_freq = tokens.interval.normal,
    icon = {
        string = icons.awake,
        color = COLOR.off,
        padding_right = tokens.spacing.lg -- the label is hidden, so mirror the left padding
    },
    label = {drawing = false}
})

local function render(out)
    local on = out:find("on", 1, true) == 1
    widget.set(awake, {icon = {color = on and COLOR.on or COLOR.off}})
end

awake:subscribe("mouse.clicked", function()
    shell.run(TOGGLE, render)
end)

widget.poll(awake, function()
    shell.run(STATUS, render)
end)
