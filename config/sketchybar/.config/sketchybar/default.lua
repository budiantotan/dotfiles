local tokens = require("theme.tokens")

local color = tokens.color

sbar.default({
    icon = {
        font = tokens.font.icon,
        color = color.fg.primary,
        padding_left = tokens.spacing.lg,
        padding_right = tokens.spacing.sm
    },
    label = {
        font = tokens.font.text,
        color = color.fg.primary,
        padding_left = tokens.spacing.sm,
        padding_right = tokens.spacing.lg
    },
    background = {
        height = tokens.height.pill,
        corner_radius = tokens.radius.lg,
        color = color.surface.pill
    },
    popup = {
        align = "center",
        height = tokens.popup.slot,
        background = {
            color = color.surface.popup,
            border_color = color.border.popup,
            border_width = tokens.border_width,
            corner_radius = tokens.radius.md,
            shadow = {
                drawing = true
            }
        },
        blur_radius = tokens.blur
    },
    padding_left = tokens.spacing.xs,
    padding_right = tokens.spacing.xs
})
