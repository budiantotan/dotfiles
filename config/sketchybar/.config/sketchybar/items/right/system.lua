local icons = require("theme.icons")
local shell = require("lib.shell")
local status = require("lib.status")
local tokens = require("theme.tokens")
local widget = require("lib.widget")

-- CPU and RAM usage, refreshed together. Clicking either opens Activity Monitor.

-- Constant for the life of the machine, so read once instead of on every tick.
local function hardware()
    local pipe = io.popen("sysctl -n hw.logicalcpu hw.memsize 2>/dev/null")
    local out = pipe and pipe:read("*a") or ""
    if pipe then
        pipe:close()
    end
    local cores, memory = out:match("(%d+)%s+(%d+)")
    return tonumber(cores) or 1, tonumber(memory) or 1
end

local CORES, MEMORY = hardware()

local CMD = string.format([[
cpu=$(ps -A -o %%cpu= | awk -v n=%d '{s+=$1} END {printf "%%d", s/n}')
ram=$(vm_stat | awk -v mem=%d '/page size of/ {ps=$8} /Anonymous pages/ {a=$3} /Pages purgeable/ {p=$3} /Pages wired down/ {w=$4} /occupied by compressor/ {c=$5} END {printf "%%d", (a-p+w+c)*ps*100/mem}')
echo "$cpu $ram"
]], CORES, MEMORY)

-- Right side renders right to left: RAM is added first so CPU ends up left of it
local ram = sbar.add("item", "system.ram", {
    position = "right",
    icon = {string = icons.ram},
    label = {string = "--%"}
})

local cpu = sbar.add("item", "system.cpu", {
    position = "right",
    update_freq = tokens.interval.fast,
    icon = {string = icons.cpu},
    label = {string = "--%"}
})

local function show(item, pct)
    widget.set(item, {label = {string = pct .. "%", color = status.usage(pct)}})
end

local function update()
    shell.run(CMD, function(out)
        local c, r = out:match("(%d+)%s+(%d+)")
        c, r = tonumber(c), tonumber(r)
        if not c or not r then
            local unreadable = {label = {string = "!", color = tokens.color.status.warn}}
            widget.set(cpu, unreadable)
            widget.set(ram, unreadable)
            return
        end
        show(cpu, c)
        show(ram, r)
    end)
end

local function open_activity_monitor()
    sbar.exec("open -a 'Activity Monitor'")
end

cpu:subscribe("mouse.clicked", open_activity_monitor)
ram:subscribe("mouse.clicked", open_activity_monitor)
widget.poll(cpu, update)
