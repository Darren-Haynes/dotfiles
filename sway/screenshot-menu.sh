#!/usr/bin/env bash
set -euo pipefail

choice=$(
    printf '%s\n' \
        'Copy selected area' \
        'Copy active output' \
        'Copy active window' \
        'Save selected area' \
        'Save active output' \
        'Save active window' \
        'Edit selected area' \
        'Edit active output' \
        'Edit active window' |
        rofi -dmenu -i -p 'Screenshot' -theme bubblegum
)

[ -n "$choice" ] || exit 0

# Let the menu disappear before grimshot captures the screen.
sleep 0.3

case "$choice" in
    'Copy selected area')
        grimshot --notify copy area
        ;;
    'Copy active output')
        grimshot --notify copy output
        ;;
    'Copy active window')
        grimshot --notify copy active
        ;;
    'Save selected area')
        mkdir -p "$HOME/Pictures/Screenshots"
        grimshot --notify save area "$HOME/Pictures/Screenshots/$(date +%F_%H-%M-%S).png"
        ;;
    'Save active output')
        mkdir -p "$HOME/Pictures/Screenshots"
        grimshot --notify save output "$HOME/Pictures/Screenshots/$(date +%F_%H-%M-%S).png"
        ;;
    'Save active window')
        mkdir -p "$HOME/Pictures/Screenshots"
        grimshot --notify save active "$HOME/Pictures/Screenshots/$(date +%F_%H-%M-%S).png"
        ;;
    'Edit selected area')
        grimshot save area - | swappy -f -
        ;;
    'Edit active output')
        grimshot save output - | swappy -f -
        ;;
    'Edit active window')
        grimshot save active - | swappy -f -
        ;;
esac
