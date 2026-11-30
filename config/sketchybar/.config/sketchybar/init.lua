-- Locate the config from this file, so it works however it is launched
local source = debug.getinfo(1, "S").source:gsub("^@", "")
local config_dir = source:match("^(.*)/init%.lua$") or "."
local data_dir = os.getenv("XDG_DATA_HOME") or ((os.getenv("HOME") or "") .. "/.local/share")

-- Prepend, so the config's own modules win over any same-named system module
package.path = config_dir .. "/?.lua;" .. config_dir .. "/?/init.lua;" .. package.path
package.cpath = data_dir .. "/sketchybar_lua/?.so;" .. package.cpath

sbar = require("sketchybar")

-- Bundle the entire initial configuration into a single message to sketchybar
sbar.begin_config()
sbar.hotload(true)
require("bar")
require("default")
require("items")
sbar.end_config()

sbar.event_loop()
