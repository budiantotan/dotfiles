# SketchyBar config

Lua config for [SketchyBar](https://github.com/FelixKratz/SketchyBar) using
[SbarLua](https://github.com/FelixKratz/SbarLua), with OmniWM workspaces. It is the stow package
`config/sketchybar` in the dotfiles repo.

## What is on the bar

| Side                 | Items                                                                       |
| -------------------- | --------------------------------------------------------------------------- |
| Left                 | OmniWM workspace pills (app icons per workspace), front app (icon + name)   |
| Right, left to right | meeting, mail, Slack badge (optional), keep-awake, CPU, RAM, battery, clock |

## Requirements

Everything installable is in `profiles/common/Brewfile` (`sketchybar`, `lua`, `jq`, `ical-buddy`,
`omniwm`, the JetBrains Mono and `sketchybar-app-font` font casks). The Slack desktop app is optional and
not in the Brewfile.

| Needed for  | Tool                                                                                                                      |
| ----------- | ------------------------------------------------------------------------------------------------------------------------- |
| everything  | `sketchybar`, `lua`, `git`, `make` (SbarLua is built on first run)                                                        |
| workspaces  | OmniWM with IPC enabled (`ipcEnabled = true`, tracked in `config/omniwm/.config/omniwm/settings.toml`), `omniwmctl`, `jq` |
| meetings    | `icalBuddy` (`brew install ical-buddy`) and Calendar access for SketchyBar                                                |
| mail        | Mail.app with "Badge app icon" enabled in System Settings > Notifications                                                 |
| Slack badge | Slack desktop app (optional; the item is skipped when it is not installed), badge enabled likewise                        |

Fonts: JetBrainsMono Nerd Font and `sketchybar-app-font`. The steps for updating the icon map are
in the header of `theme/app_icons.lua`.

## Layout

```
sketchybarrc        bootstrap: builds the pinned SbarLua commit if missing or if Lua was upgraded, then runs init.lua
init.lua            finds the config dir, sets package paths, loads bar, default and items
bar.lua             the bar itself
default.lua         defaults every item inherits (paddings, pill background, popup style)
theme/              colors (raw palette) -> tokens (semantic roles, scale, timer intervals, font roles); fonts, icons, app_icons
lib/                small helpers: shell (quoting, exec), text, widget (polling, de-duplicated set), status, schedule (which meeting to show, pure), badge (Dock badge items), watcher
providers/          system adapters with no UI: calendar (icalBuddy + parsing), omniwm (+ omniwm_watch.sh)
items/              items/init.lua loads each item in isolation; left/ and right/ hold one file per item
tests/run.lua       plain-Lua tests for parsing, link matching, shell quoting, scheduling and time formats
```

Right-hand items render right to left: the first one listed in `items/init.lua` is the
rightmost.

## Conventions

**Theming**

- Take every colour, spacing, interval and font from `theme/tokens.lua`; never use raw values or
  `theme/colors.lua` in an item.
- The look is a full-width translucent bar (`base` at 60% alpha) with every item in its own pill
  (`mantle`), Catppuccin Mocha, JetBrainsMono Nerd Font and a blue accent. Keep the bar translucent.
- Put a property in `default.lua` only when every item can inherit it. `position`, `update_freq` and
  `updates` stay per item: a default would also reach popup rows and pills.
- Remove comments that narrate history or restate the code. Keep ones that explain a non-obvious why.

**Items**

- One file per item in `items/left` or `items/right`, listed in `items/init.lua`. Items are loaded
  with `pcall`, so a failing item logs `[items] <module>: <error>` and the rest of the bar still loads.
- Poll with `lib/widget.lua` (`poll`, `set`). `widget.set` drops a message that repeats the previous
  one, so change an item's state only through it, or through properties no `widget.set` call touches.
- Run shell commands with `lib/shell.lua` (`run` gives output, success flag and exit code). Never call
  `os.execute` or `io.popen` inside a handler; they block the event loop. Quote anything untrusted
  with `shell.quote`.
- Subscribe to each event once per item. A second `subscribe` to the same event on the same item is
  fragile; pass the extra work into the one handler.
- An item with nothing to show hides itself (`drawing = false`). An item that hides itself but must keep
  polling sets `updates = true`, because hidden items get no timer events by default.
- A failure shows a warning colour (`tokens.color.status.warn`), never a misleading empty or zero state.
- Format times with `text.clock` (12-hour, `9:05 AM`, no leading zero).
- Keep logic that needs no SketchyBar (parsing, scheduling) in `lib/` or `providers/` and test it in
  `tests/run.lua`.

## Item behaviour

**Meeting** (`items/right/meeting.lua`, logic in `lib/schedule.lua`)

- Reads today's events only (`eventsFrom:today to:today`).
- Shows the meeting in progress (green icon, `until 12:45 AM`), otherwise the next one (accent icon;
  `in 12m` under an hour, else the start time). Hidden when there is neither.
- Within 5 minutes of a start the whole pill flashes red once a second.
- Click opens a popup with the rest of today plus meetings that ended within the last hour (dimmed,
  not clickable). While the item is hidden the popup cannot be opened.
- A row with a video link (Zoom, Meet, Teams, Webex) opens it on click; a row without one does nothing.
  Links must be `https` and the host must be an allowed domain or a subdomain of one.
- A calendar problem shows a warning label. Clicking opens the privacy settings for "access" and does
  nothing for other problems.
- The popup closes shortly after the mouse leaves the item and every row. There is no click-anywhere
  helper; do not add an always-on process for this.

**Popup geometry**

- The popup is as wide as the bar item. Rows are narrower by the side padding, and their text is
  truncated to the bar label's character count (the font is monospace).
- Edge padding is `tokens.popup.padding` on all four sides and the gap between rows is
  `tokens.popup.gap`. Rows sit centred in equal slots, so keep `gap = 2 * padding`; an equal gap is not
  possible. A slot is exactly `popup.height` (`tokens.popup.slot`, set in `default.lua`) and the row
  highlight is `tokens.height.row`.

**Workspace pills** (`items/left/omniwm.lua`)

- Shown only when active or holding windows. The active workspace is a filled blue pill. Not clickable.
- Number in Bold 13, 12 px before the app icons; icons joined without spaces, at most 6 per workspace.
- If OmniWM cannot be queried twice in a row, a warning pill appears and the last good pills stay.
  A hidden pill gets no events, so the always-drawn `omniwm.driver` item receives the triggers.

**Other items**

- CPU and RAM: dynamic width, no fixed label width. Clicking either opens Activity Monitor and nothing
  more; switching its tab would need an Accessibility permission or a relaunch.
- Battery: the charging glyph and green show whenever the Mac is on AC power. Levels: 5, 25, 50, 75, 100.
- Keep-awake: toggles `caffeinate -di`; one glyph, on/off shown by colour.
- Clock: `Tuesday 01/12 12:13 AM`, date in the icon slot, time in the label in the accent colour.
- Mail and Slack: show the app's Dock badge through `lib/badge.lua` (`badge.add`), hidden when the app is
  not running or has no badge; clicking opens the app. Use `badge.add` for any further badge item. The
  badge exists only if the app's "Badge app icon" is enabled in System Settings > Notifications, and its
  count follows that app's own rules (for Mail, not necessarily the inbox alone). Mail is never launched.
- Badge text is shown as is: a number, or a dot for Slack unread channels without mentions.

## Integration notes

- **icalBuddy** needs Calendar permission for the process that runs it, which is SketchyBar, not your
  shell (a terminal without access prints "No calendars"). `-ps` treats the first and last character
  as delimiters. `eventsToday` drops the date from times and `now-1h` is ignored (it returns the
  whole day), so use an explicit range and apply time windows in Lua. Exit code 127 means it is not
  installed; output starting with `error:` means permission.
- **OmniWM:** `omniwmctl` fails with `transport_failure` unless `ipcEnabled = true`. Workspace and app
  fields in its JSON may be strings or objects (handled in `providers/omniwm.lua`). The watcher,
  `providers/omniwm_watch.sh`, checks every 10 s that SketchyBar is alive and ends with it. Do not try
  `pkill -f` from inside the watch command: `pkill` skips its own ancestors.
- **Pidfiles** live in `$XDG_STATE_HOME/sketchybar` (default `~/.local/state/sketchybar`).
- **SbarLua** is pinned to a commit in `sketchybarrc` (it has no tags). A stamp file records the Lua
  version it was built for and triggers a rebuild if Lua is upgraded.
- **Hot reload** is on (`sbar.hotload(true)`): saving a file reloads the bar, so a half-finished edit
  can log errors.
- **App icons:** the map and the installed `sketchybar-app-font` must come from the same release.

## Working on this config

The screen cannot be seen from an agent session, so verify through data:

- `sketchybar --query <item>` gives drawing state, labels, fonts, paddings and `bounding_rects`
  (sizes and positions); `sketchybar --query bar` lists every item.
- Logs: `/opt/homebrew/var/log/sketchybar/sketchybar.out.log` (Lua `print` and errors) and
  `sketchybar.err.log`. They keep old entries, so compare line counts before and after a reload.
- Run `sketchybar --reload` after changes. The CLI and launchd-related commands need to run outside
  the agent sandbox.
- Temporary debug hooks (custom `dbg_*` events, `print` lines) are fine for testing but must be removed
  afterwards: `grep -rn 'dbg_\|TEMP' .` should find nothing.
- Prefer short answers, a plan before large changes, and verification before claims.

## Tests

```sh
cd ~/.config/sketchybar && lua tests/run.lua
```
