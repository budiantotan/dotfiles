local app_icons = require("theme.app_icons")
local tokens = require("theme.tokens")

-- Icon and name of the focused application.
-- `updates = true` so it follows the focused app even while the bar is not shown.
local front_app = sbar.add("item", "front_app", {
    position = "left",
    display = "active",
    updates = true,
    icon = {
        font = tokens.font.app_icon,
        string = app_icons["Default"],
        color = tokens.color.fg.accent,
        padding_right = tokens.spacing.lg
    },
    label = {
        font = tokens.font.text_strong,
        padding_left = 0
    }
})

local function show(name)
    front_app:set({
        icon = {string = app_icons[name] or app_icons["Default"]},
        label = {string = name}
    })
end

front_app:subscribe("front_app_switched", function(env)
    show(env.INFO)
end)

-- front_app_switched only fires on change, so seed the initial value
sbar.exec("lsappinfo info -only name \"$(lsappinfo front)\"", function(out)
    local name = tostring(out):match('"LSDisplayName"="(.-)"')
    if name then
        show(name)
    end
end)
