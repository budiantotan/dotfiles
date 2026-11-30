local tokens = require("theme.tokens")

sbar.bar({
    topmost = "window",
    height = tokens.height.bar,
    color = tokens.color.bar,
    padding_left = tokens.spacing.lg,
    padding_right = tokens.spacing.lg
})
