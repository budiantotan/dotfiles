-- Design tokens: the only place items should look for colours, spacing and fonts.
-- Layers: theme/colors.lua (raw palette) -> this file (semantic roles, scale, intervals) -> items.
local colors = require("theme.colors")
local fonts = require("theme.fonts")

local spacing = {
    xs = 2,
    sm = 4,
    md = 8,
    lg = 12
}

local height = {
    bar = 40,
    pill = 30,
    row = 24 -- popup rows
}

-- Rows sit centred in slots, so the gap between two rows is twice the space between a row
-- and the popup edge. `padding` is that edge space, used on all four sides.
local popup_padding = spacing.md
local popup_gap = 2 * popup_padding

return {
    color = {
        transparent = colors.transparent,
        bar = colors.with_alpha(colors.base, .6),
        surface = {
            pill = colors.mantle, -- default item background (popup rows override it)
            hover = colors.surface0,
            active = colors.blue, -- the active workspace
            popup = colors.mantle
        },
        fg = {
            primary = colors.text,
            disabled = colors.overlay0,
            on_accent = colors.crust, -- text drawn on an accent or status fill
            accent = colors.blue
        },
        status = {
            ok = colors.green,
            warn = colors.peach,
            crit = colors.red
        },
        border = {
            popup = colors.surface1
        }
    },

    spacing = spacing,
    radius = {
        md = 8,
        lg = 12
    },
    height = height,
    popup = {
        padding = popup_padding,
        gap = popup_gap,
        slot = height.row + popup_gap -- one row plus the gap to the next
    },
    border_width = 2,
    blur = 20,
    motion = {
        curve = "tanh",
        fast = 8
    },

    -- Seconds between timer refreshes
    interval = {
        flash = 1,
        fast = 5,
        clock = 15,
        normal = 30,
        minute = 60,
        slow = 120
    },

    font = {
        text = fonts.get("text", "Semibold", "lg"),
        text_strong = fonts.get("text", "Bold", "lg"),
        numeric = fonts.get("numeric", "Bold", "md"),
        icon = fonts.get("icon", "Regular", "lg"),
        app_icon = fonts.get("app_icon", "Regular", "xl")
    }
}
