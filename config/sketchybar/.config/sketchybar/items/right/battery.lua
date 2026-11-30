local icons = require("theme.icons")
local shell = require("lib.shell")
local status = require("lib.status")
local tokens = require("theme.tokens")
local widget = require("lib.widget")

-- Glyph by charge: the first level whose `max` is at least the charge.
local LEVELS = {
    {max = 12, icon = icons.battery._5},
    {max = 37, icon = icons.battery._25},
    {max = 62, icon = icons.battery._50},
    {max = 87, icon = icons.battery._75},
    {max = 100, icon = icons.battery._100}
}

local battery = sbar.add("item", "battery", {
    position = "right",
    update_freq = tokens.interval.slow
})

local function glyph(charge, charging)
    if charging then
        return icons.battery.charging
    end
    for _, level in ipairs(LEVELS) do
        if charge <= level.max then
            return level.icon
        end
    end
    return LEVELS[#LEVELS].icon
end

local function update()
    shell.run("pmset -g batt", function(out)
        local charge = tonumber(out:match("(%d+)%%"))
        if not charge then
            -- no battery (desktop Mac)
            widget.set(battery, {drawing = false})
            return
        end
        local charging = out:find("AC Power", 1, true) ~= nil
        widget.set(battery, {
            drawing = true,
            icon = {string = glyph(charge, charging), color = status.charge(charge, charging)},
            label = {string = charge .. "%"}
        })
    end)
end

widget.poll(battery, update, {"routine", "forced", "power_source_change", "system_woke"})
