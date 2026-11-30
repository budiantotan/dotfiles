#!/bin/sh
# Pushes OmniWM changes to SketchyBar as the `omniwm_workspace_changed` event.
# `--reconnect` keeps omniwmctl alive across OmniWM restarts. The script also checks
# that SketchyBar is still there and ends with it, instead of outliving the bar.
EVENT=omniwm_workspace_changed

bar_alive() {
    sketchybar --query bar >/dev/null 2>&1
}

while bar_alive; do
    omniwmctl watch active-workspace,windows-changed --reconnect \
        --exec sketchybar --trigger "$EVENT" &
    watch=$!
    # Wait until the watcher ends or the bar goes away
    while kill -0 "$watch" 2>/dev/null && bar_alive; do
        sleep 10
    done
    kill "$watch" 2>/dev/null
    sleep 1
done
