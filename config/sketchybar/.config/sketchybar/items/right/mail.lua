local badge = require("lib.badge")
local icons = require("theme.icons")
local tokens = require("theme.tokens")

-- Unread count from Mail's Dock badge: hidden when Mail is not running or has no badge.
-- It never launches Mail. Mail must have "Badge app icon" enabled in System Settings >
-- Notifications, otherwise nothing is shown.
badge.add({
    name = "mail",
    app = "Mail",
    icon = {string = icons.mail},
    interval = tokens.interval.minute
})
