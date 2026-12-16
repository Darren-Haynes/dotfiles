#!/bin/bash

# Warn once at 10% and suspend after the 5% warning while discharging.

bat=$(find /sys/class/power_supply -maxdepth 1 -type l -name 'BAT*' | sort | head -n1)
[ -n "$bat" ] || exit 0

warned_10=false

on_ac() {
    local ac
    for ac in /sys/class/power_supply/A*/online; do
        [ "$(cat "$ac" 2>/dev/null)" = "1" ] && return 0
    done
    return 1
}

while :; do
    capacity=$(cat "$bat/capacity" 2>/dev/null || true)
    status=$(cat "$bat/status" 2>/dev/null || true)

    if [ "$status" != "Discharging" ] || on_ac; then
        warned_10=false
    elif [ "$capacity" -le 5 ] 2>/dev/null; then
        notify-send -u critical -a "Low battery" \
            "Laptop suspending" \
            "Battery is at ${capacity}%; suspending now to prevent shutdown."
        sleep 5
        systemctl suspend
        exit 0
    elif [ "$capacity" -le 10 ] 2>/dev/null && [ "$warned_10" = false ]; then
        notify-send -u critical -a "Low battery" \
            "Low battery" \
            "Battery is at ${capacity}%. Please connect the charger."
        warned_10=true
    elif [ "$capacity" -gt 10 ] 2>/dev/null; then
        warned_10=false
    fi

    sleep 30
done
