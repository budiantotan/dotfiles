-- Maps measurements to status colours, in one place.
local tokens = require("theme.tokens")

local color = tokens.color

local M = {}

-- Usage in percent: higher is worse.
M.USAGE = {
    warn = 75,
    crit = 90
}

-- Battery charge in percent: lower is worse.
M.CHARGE = {
    warn = 25,
    crit = 10
}

function M.usage(pct)
    if pct >= M.USAGE.crit then
        return color.status.crit
    elseif pct >= M.USAGE.warn then
        return color.status.warn
    end
    return color.fg.primary
end

function M.charge(pct, charging)
    if charging then
        return color.status.ok
    elseif pct <= M.CHARGE.crit then
        return color.status.crit
    elseif pct <= M.CHARGE.warn then
        return color.status.warn
    end
    return color.fg.primary
end

return M
