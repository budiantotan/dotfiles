-- One failing item must not take the whole bar down, so each is loaded in isolation.
local ITEMS = {
    -- Left
    "items.left.omniwm",
    "items.left.front_app",

    -- Right (rendered right to left: the first one listed is the rightmost)
    "items.right.clock",
    "items.right.battery",
    "items.right.system",
    "items.right.awake",
    "items.right.slack",
    "items.right.mail",
    "items.right.meeting"
}

for _, name in ipairs(ITEMS) do
    local ok, err = pcall(require, name)
    if not ok then
        print("[items] " .. name .. ": " .. tostring(err))
    end
end
