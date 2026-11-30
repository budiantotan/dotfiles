local text = require("lib.text")
local tokens = require("theme.tokens")
local widget = require("lib.widget")

-- "Monday 30/11 10:16 PM": the date sits in the icon slot, the time in the label.
local clock = sbar.add("item", "clock", {
    position = "right",
    update_freq = tokens.interval.clock, -- the display only changes once a minute
    label = {color = tokens.color.fg.accent}
})

local function update()
    widget.set(clock, {
        icon = {string = os.date("%A %d/%m")},
        label = {string = text.clock()}
    })
end

widget.poll(clock, update)
