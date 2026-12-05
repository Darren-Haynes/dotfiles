#!/usr/bin/env bash
# Waybar custom module: battery power draw in watts (current_now * voltage_now).
# Prints nothing and exits if no battery is present.
bat=$(ls -d /sys/class/power_supply/BAT* 2>/dev/null | head -n1)
[ -n "$bat" ] || exit 0

status=$(cat "$bat/status")
awk -v i="$(cat "$bat/current_now")" -v v="$(cat "$bat/voltage_now")" -v s="$status" 'BEGIN {
    w = i * v / 1e12
    class = (s == "Charging") ? "charging" : ((s == "Discharging") ? "discharging" : "idle")
    printf "{\"text\": \"%.1f W\", \"tooltip\": \"%s\", \"class\": \"%s\"}\n", w, s, class
}'
