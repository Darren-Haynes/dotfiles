#!/bin/bash
# Rofi Wi-Fi picker built on nmcli: lists networks (centered, like the other menus), connects
# to the one you pick, and asks for a password in a rofi box when needed.
#   wifi-menu.sh          open the menu
#   wifi-menu.sh --list   print the parsed network list (for debugging)

THEME_STR='listview { lines: 12; }'

menu() {
    rofi -dmenu -i -format i -p "$1" -theme bubblegum -theme-str "$THEME_STR"
}

notify() { notify-send -a Wi-Fi "Wi-Fi" "$1"; }

# Fills ssids[] and lines[] (strongest entry per SSID, active network marked).
scan() {
    ssids=() lines=()
    local -A seen=()
    local inuse signal sec ssid mark lock
    while IFS=: read -r inuse signal sec ssid; do
        [ -n "$ssid" ] && [ -z "${seen[$ssid]:-}" ] || continue
        seen[$ssid]=1
        mark=" "; [ "$inuse" = "*" ] && mark="✓"
        lock=" "; [ -n "$sec" ] && [ "$sec" != "--" ] && lock="🔒"
        ssids+=("$ssid")
        lines+=("$mark  $(printf '%-28s' "$ssid") ${signal}%  $lock")
    done < <(nmcli --escape no -t -f IN-USE,SIGNAL,SECURITY,SSID device wifi list --rescan no \
                 | sort -t: -k2,2nr)
}

connect() {
    local ssid="$1" out pw existed=0
    nmcli -g NAME connection show | grep -qFx "$ssid" && existed=1
    notify "Connecting to $ssid…"
    if out=$(nmcli --wait 20 device wifi connect "$ssid" 2>&1); then
        notify "Connected to $ssid"
        return
    fi
    if grep -qiE "secrets|password" <<<"$out"; then
        pw=$(rofi -dmenu -password -p "Password for $ssid" -theme bubblegum \
                 -theme-str "$THEME_STR listview { enabled: false; }" </dev/null) || return
        if out=$(printf '%s\n' "$pw" | nmcli --wait 20 --ask device wifi connect "$ssid" 2>&1); then
            notify "Connected to $ssid"
            return
        fi
    fi
    # Don't leave a half-made profile behind after a failed first attempt.
    (( existed )) || nmcli connection delete id "$ssid" >/dev/null 2>&1
    notify "Could not connect to $ssid"
}

radio=$(nmcli radio wifi)
if [ "$radio" != "enabled" ]; then
    [ "${1:-}" = "--list" ] && { echo "Wi-Fi is off"; exit 0; }
    choice=$(printf '%s\n' "Turn Wi-Fi on" | menu "Wi-Fi") && nmcli radio wifi on
    exit 0
fi

scan
[ "${1:-}" = "--list" ] && { printf '%s\n' "${lines[@]}"; exit 0; }

extra=("↻  Rescan" "⏻  Turn Wi-Fi off")
idx=$(printf '%s\n' "${lines[@]}" "${extra[@]}" | menu "Wi-Fi") || exit 0
[ -n "$idx" ] || exit 0

if (( idx < ${#ssids[@]} )); then
    connect "${ssids[idx]}"
elif (( idx == ${#ssids[@]} )); then
    nmcli device wifi rescan >/dev/null 2>&1
    sleep 2
    exec "$0"
else
    nmcli radio wifi off
fi
