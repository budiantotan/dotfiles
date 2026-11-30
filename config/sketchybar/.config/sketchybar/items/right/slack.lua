local app_icons = require("theme.app_icons")
local badge = require("lib.badge")
local shell = require("lib.shell")
local tokens = require("theme.tokens")

-- Optional: nothing is added when Slack is not installed (reload the bar after installing it).
local function installed()
    local user_apps = shell.quote((os.getenv("HOME") or "") .. "/Applications/Slack.app")
    return os.execute("[ -d /Applications/Slack.app ] || [ -d " .. user_apps .. " ]") == true
end

if not installed() then
    return
end

-- A badge changes when you leave Slack, so also refresh when the focused app changes.
local events = {"routine", "forced", "system_woke", "front_app_switched"}

badge.add({
    name = "slack",
    app = "Slack",
    icon = {string = app_icons["Slack"], font = tokens.font.app_icon},
    events = events
})
