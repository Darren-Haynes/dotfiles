#!/bin/bash
# Show the btop scratchpad (fullscreen); start it first if it isn't running.
# Same behaviour as the Mod+Shift+Return binding; used by the waybar CPU,
# memory and temperature modules.

show() {
    swaymsg '[app_id="foot-scratchpad"] scratchpad show, fullscreen enable' >/dev/null 2>&1
}

show && exit 0
foot -a foot-scratchpad btop &
sleep 0.3
show
