#!/bin/bash
# Load ~/.ssh/id_ed25519 into the login session's ssh-agent: the one lightdm
# starts around sway, or, on the Sway spin, the GNOME keyring's gcr-ssh-agent.
# Prompts once per login via rofi. Does nothing if the key is already loaded.

KEY="$HOME/.ssh/id_ed25519"
[ -r "$KEY" ] || exit 0
if [ -z "$SSH_AUTH_SOCK" ] && [ -S "$XDG_RUNTIME_DIR/gcr/ssh" ]; then
    export SSH_AUTH_SOCK="$XDG_RUNTIME_DIR/gcr/ssh"
    dbus-update-activation-environment --systemd SSH_AUTH_SOCK
fi
[ -n "$SSH_AUTH_SOCK" ] || exit 0

fp=$(ssh-keygen -lf "$KEY.pub" 2>/dev/null | awk '{print $2}')
if [ -n "$fp" ] && ssh-add -l 2>/dev/null | grep -qF "$fp"; then
    exit 0
fi

SSH_ASKPASS="$HOME/Dotfiles/sway/ssh-askpass-rofi.sh" \
SSH_ASKPASS_REQUIRE=force \
    ssh-add -q "$KEY" </dev/null
