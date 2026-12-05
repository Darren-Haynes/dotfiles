#!/bin/bash
# Suspend only when running on battery (called by swayidle on the laptop).
# Stays awake on AC.

for ac in /sys/class/power_supply/A*/online; do
    [ "$(cat "$ac" 2>/dev/null)" = "1" ] && exit 0
done
systemctl suspend
