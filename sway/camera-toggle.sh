#!/bin/bash
# Waybar camera switch. The camera is "off" when the uvcvideo driver is unloaded.
#   camera-toggle.sh status   -> waybar JSON (empty text, so hidden, if no USB camera)
#   camera-toggle.sh toggle   -> load/unload uvcvideo (needs the sudoers rule that
#                                install.sh creates)

MODPROBE=/usr/bin/modprobe

has_camera() {
    grep -qs '^0e$' /sys/bus/usb/devices/*/bInterfaceClass
}

loaded() {
    [ -d /sys/module/uvcvideo ]
}

case "${1:-status}" in
    status)
        if ! has_camera && ! loaded; then
            printf '{"text":""}\n'
        elif loaded; then
            printf '{"text":"cam","alt":"on","class":"on","tooltip":"Camera on (click to disable)"}\n'
        else
            printf '{"text":"cam","alt":"off","class":"off","tooltip":"Camera off (click to enable)"}\n'
        fi
        ;;
    toggle)
        if loaded; then
            # wireplumber's camera monitor keeps uvcvideo busy; pause it while unloading
            systemctl --user stop wireplumber.service
            sudo -n "$MODPROBE" -r uvcvideo || notify-send -u critical "Camera" "Could not disable: an app is probably using it."
            systemctl --user start wireplumber.service
        else
            sudo -n "$MODPROBE" uvcvideo || notify-send -u critical "Camera" "Could not enable the camera."
        fi
        ;;
    *)
        echo "usage: ${0##*/} status|toggle" >&2; exit 2 ;;
esac
