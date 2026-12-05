#!/bin/bash
# Laptop: power-saver profile on battery, balanced on AC (tuned-ppd).
# Re-evaluates on every upower event, so plugging/unplugging switches at once;
# a manual choice from waybar sticks until the next plug event.

set_profile() {
    gdbus call --system --dest net.hadess.PowerProfiles \
        --object-path /net/hadess/PowerProfiles \
        --method org.freedesktop.DBus.Properties.Set \
        net.hadess.PowerProfiles ActiveProfile "<'$1'>" >/dev/null
}

on_ac() {
    local ac
    for ac in /sys/class/power_supply/A*/online; do
        [ "$(cat "$ac" 2>/dev/null)" = "1" ] && return 0
    done
    return 1
}

last=""
apply() {
    local state=battery profile=power-saver
    if on_ac; then state=ac profile=balanced; fi
    [ "$state" = "$last" ] && return
    last="$state"
    set_profile "$profile"
}

apply
upower --monitor | while read -r _; do
    apply
done
