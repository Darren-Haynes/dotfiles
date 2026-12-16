#!/bin/bash

# Notify when a new process opens the discrete GPU render node.

device=/dev/dri/renderD129
[ -e "$device" ] || exit 0

declare -A known=()
initialized=false

while :; do
    declare -A current=()

    while read -r pid; do
        [ -n "$pid" ] || continue
        current["$pid"]=1

        if [ "$initialized" = true ] && [ -z "${known[$pid]+present}" ]; then
            name=$(cat "/proc/$pid/comm" 2>/dev/null || printf 'An application')
            notify-send -a "Discrete GPU" \
                "Discrete GPU in use" \
                "$name started using the discrete GPU."
        fi
    done < <(lsof -t "$device" 2>/dev/null | sort -u)

    known=()
    for pid in "${!current[@]}"; do
        known["$pid"]=1
    done
    initialized=true
    sleep 2
done
