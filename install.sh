#!/usr/bin/env bash
# ==============================================================================
# Fedora 45 Sway (Wayland-only) bootstrap for ~/Dotfiles
#
#   git clone <your dotfiles repo> ~/Dotfiles && cd ~/Dotfiles && git checkout sway
#   ./install.sh              # everything
#   ./install.sh --dry-run    # print what would happen, change nothing
#   ./install.sh --links-only # only (re)create symlinks/config, no installs
#
# Idempotent: safe to re-run. Existing non-symlink files that would be replaced
# are moved aside as <name>.bak.<timestamp>, never deleted.
#
# NOTE: this file is public. It must contain no secrets, keys, tokens, emails or
# passphrases. Anything private (git identity, SSH key, private aliases) is
# handled outside this repo, see the "Private setup" notes printed at the end.
# ==============================================================================
set -euo pipefail

DOTFILES="$HOME/Dotfiles"
STAMP="$(date +%Y%m%d-%H%M%S)"
DRY_RUN=0
LINKS_ONLY=0
NEED_REBOOT=0

for arg in "$@"; do
    case "$arg" in
        --dry-run)    DRY_RUN=1 ;;
        --links-only) LINKS_ONLY=1 ;;
        -h|--help)    sed -n '2,13p' "${BASH_SOURCE[0]}" | sed 's/^# \{0,1\}//'; exit 0 ;;
        *) echo "Unknown option: $arg (try --help)" >&2; exit 2 ;;
    esac
done

# --- helpers ------------------------------------------------------------------
log()  { printf '\n\033[1;35m==>\033[0m \033[1m%s\033[0m\n' "$*"; }
info() { printf '    %s\n' "$*"; }
short() { printf '%s' "~${1#"$HOME"}"; }
warn() { printf '\033[1;33m[warn]\033[0m %s\n' "$*" >&2; }
die()  { printf '\033[1;31m[error]\033[0m %s\n' "$*" >&2; exit 1; }

run() {
    if (( DRY_RUN )); then
        printf '    [dry-run] %s\n' "$*"
    else
        "$@"
    fi
}

# link <target inside repo> <link path>
link() {
    local target="$1" dest="$2"
    if [ ! -e "$target" ]; then
        warn "not in repo, skipping: ${target#"$HOME"/}"
        return 0
    fi
    if [ -L "$dest" ] && [ "$(readlink "$dest")" = "$target" ]; then
        info "ok      $(short "$dest")"
        return 0
    fi
    run mkdir -p "$(dirname "$dest")"
    if [ -e "$dest" ] || [ -L "$dest" ]; then
        info "backup  $(short "$dest") -> $(basename "$dest").bak.$STAMP"
        run mv "$dest" "$dest.bak.$STAMP"
    fi
    run ln -s "$target" "$dest"
    info "linked  $(short "$dest")"
}

# --- preflight ----------------------------------------------------------------
preflight() {
    (( EUID != 0 )) || die "Run as your normal user, not root (sudo is used where needed)."

    # Several configs/scripts reference ~/Dotfiles directly.
    local here
    here="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd -P)"
    [ "$here" = "$(cd "$DOTFILES" 2>/dev/null && pwd -P)" ] \
        || die "This repo must live at ~/Dotfiles (found it at $here)."

    if (( ! LINKS_ONLY )); then
        [ -r /etc/fedora-release ] || die "This script targets Fedora."
        command -v dnf >/dev/null || die "dnf not found."
        info "$(cat /etc/fedora-release)"
        (( DRY_RUN )) || sudo -v
    fi
}

# --- repositories ---------------------------------------------------------------
setup_repos() {
    log "Enabling repositories"
    local fedora_ver; fedora_ver="$(rpm -E %fedora)"

    run sudo dnf install -y dnf5-plugins

    # RPM Fusion (free): full ffmpeg/x264 so wf-recorder's libx264 works
    if ! rpm -q rpmfusion-free-release >/dev/null 2>&1; then
        run sudo dnf install -y \
            "https://mirrors.rpmfusion.org/free/fedora/rpmfusion-free-release-${fedora_ver}.noarch.rpm"
    fi

    # COPRs (third party, not in the main Fedora repos)
    #   swayfx  : sway fork with blur/rounded corners (replaces stock sway)
    #   yazi    : yazi + resvg
    #   zellij  : terminal multiplexer
    #   hyprland: hyprpicker (colour picker, bound to $mod+Shift+x)
    local copr
    for copr in swayfx/swayfx lihaohong/yazi varlad/zellij nett00n/hyprland; do
        run sudo dnf copr enable -y "$copr"
    done

    # Brave
    if [ ! -f /etc/yum.repos.d/brave-browser.repo ]; then
        run sudo dnf config-manager addrepo \
            --from-repofile=https://brave-browser-rpm-release.s3.brave.com/brave-browser.repo
    fi
}

# --- packages (all Wayland-native or CLI; nothing here needs an X server) -------
install_packages() {
    log "Installing packages"

    # swayfx conflicts with / replaces stock sway (and provides "sway", so the
    # Fedora sway-config package stays happy).
    run sudo dnf install -y --allowerasing swayfx

    # Full ffmpeg from RPM Fusion (needs libx264 for wf-recorder)
    if rpm -q ffmpeg-free >/dev/null 2>&1; then
        run sudo dnf swap -y ffmpeg-free ffmpeg --allowerasing
    else
        run sudo dnf install -y ffmpeg
    fi

    local pkgs=(
        # Shell & CLI
        zsh git git-delta curl lsd fzf vim-enhanced neovim jq btop yazi zellij
        ImageMagick mpv gocryptfs python3-ipython xdg-utils flatpak
        # C# development (Neovim's Mason installs OmniSharp, which needs the SDK and unzip)
        dotnet-sdk-10.0 unzip
        # Sway session pieces (most ship with the Sway spin; dnf skips what's there)
        waybar foot rofi dunst swaybg swayidle swaylock
        grim slurp grimshot swappy wl-clipboard cliphist
        wf-recorder wayvnc hyprpicker tesseract tesseract-langpack-eng
        libnotify pavucontrol NetworkManager-tui blueman
        xdg-desktop-portal-wlr xdg-desktop-portal-gtk gtk-update-icon-cache
        # GUI apps
        Thunar speedcrunch qt6-qtwayland
        brave-browser qutebrowser
        # Fonts (Fira Code, Font Awesome icons for waybar, emoji)
        fira-code-fonts fontawesome-6-free-fonts fontawesome-6-brands-fonts
        google-noto-color-emoji-fonts
    )
    run sudo dnf install -y --skip-unavailable "${pkgs[@]}"

    # The Sway spin ships mako; this setup uses dunst. Two notification daemons
    # fight over org.freedesktop.Notifications.
    if rpm -q mako >/dev/null 2>&1; then
        info "removing mako (replaced by dunst)"
        run sudo dnf remove -y mako
    fi
    # Thunar pulls in xfce4-notifyd, which D-Bus-activates and steals the
    # notification name from dunst whenever dunst isn't running. Keep it masked.
    if rpm -q xfce4-notifyd >/dev/null 2>&1; then
        info "masking xfce4-notifyd (dunst is the notification daemon)"
        run systemctl --user mask xfce4-notifyd.service
    fi
}

install_extras() {
    log "Flatpak apps (Bitwarden, Anki)"
    run sudo flatpak remote-add --if-not-exists --system flathub \
        https://dl.flathub.org/repo/flathub.flatpakrepo
    run sudo flatpak install -y --system flathub com.bitwarden.desktop
    run sudo flatpak install -y --system flathub net.ankiweb.Anki

    log "Zed editor"
    if [ -x "$HOME/.local/bin/zed" ]; then
        info "already installed"
    elif (( DRY_RUN )); then
        info "[dry-run] curl -f https://zed.dev/install.sh | sh"
    else
        curl -fsSL https://zed.dev/install.sh | sh
    fi

    log "Pure prompt (zsh)"
    local pure="$HOME/.local/share/zsh/pure"
    if [ -d "$pure/.git" ]; then
        run git -C "$pure" pull --ff-only -q
    else
        run mkdir -p "$(dirname "$pure")"
        run git clone --depth 1 https://github.com/sindresorhus/pure.git "$pure"
    fi

    log "Colloid icon theme -> per-family folder colours"
    if [ ! -d "$HOME/.local/share/icons/Colloid-Pink-Dark" ]; then
        if (( DRY_RUN )); then
            info "[dry-run] clone Colloid-icon-theme and run ./install.sh -t pink"
        else
            local tmp; tmp="$(mktemp -d)"
            git clone --depth 1 https://github.com/vinceliuice/Colloid-icon-theme "$tmp/colloid"
            (cd "$tmp/colloid" && ./install.sh -t pink)
            rm -rf "$tmp"
        fi
    else
        info "Colloid-Pink already present"
    fi
    if (( DRY_RUN )); then
        info "[dry-run] $DOTFILES/bash-scripts/make-theme-icons.sh bubblegum pink"
        info "[dry-run] $DOTFILES/bash-scripts/make-theme-accents.sh  (every other accent + shhhed, milo, sway and apathy families: GTK + icon themes)"
    else
        "$DOTFILES/bash-scripts/make-theme-icons.sh" bubblegum pink
        "$DOTFILES/bash-scripts/make-theme-accents.sh"
    fi
}

# --- symlinks & config -------------------------------------------------------------
setup_links() {
    log "Creating directories"
    run mkdir -p "$HOME/.config" "$HOME/.local/bin" \
        "$HOME/.local/share/applications" \
        "$HOME/Pictures/Wallpaper" "$HOME/Pictures/Screenshots" "$HOME/Videos"

    # Bundled wallpapers are copied (never overwritten) so you can add your own.
    local w
    for w in "$DOTFILES"/wallpapers/*; do
        [ -f "$w" ] || continue
        if [ ! -e "$HOME/Pictures/Wallpaper/$(basename "$w")" ]; then
            info "copying wallpaper $(basename "$w")"
            run cp "$w" "$HOME/Pictures/Wallpaper/"
        fi
    done

    log "Linking config into ~/.config"
    local d
    for d in sway waybar foot rofi btop yazi swappy nvim qutebrowser; do
        link "$DOTFILES/$d" "$HOME/.config/$d"
    done
    link "$DOTFILES/brave/brave-browser.desktop" \
         "$HOME/.local/share/applications/brave-browser.desktop"
    link "$DOTFILES/qutebrowser/org.qutebrowser.qutebrowser.desktop" \
         "$HOME/.local/share/applications/org.qutebrowser.qutebrowser.desktop"

    # Per-machine sway outputs: laptop = physical screen, desktop = headless VNC
    # canvas. Override with HOST_PROFILE=desktop|laptop; default is laptop when a
    # battery is present. An existing sway/host.conf is kept.
    local profile="${HOST_PROFILE:-}"
    if [ -z "$profile" ]; then
        if compgen -G "/sys/class/power_supply/BAT*" >/dev/null; then profile=laptop; else profile=desktop; fi
    fi
    if [ -e "$DOTFILES/sway/host.conf" ] || [ -L "$DOTFILES/sway/host.conf" ]; then
        info "ok      sway/host.conf (kept)"
    else
        info "host profile: $profile"
        run ln -s "hosts/$profile.conf" "$DOTFILES/sway/host.conf"
    fi
    link "$DOTFILES/zellij/config.kdl"   "$HOME/.config/zellij/config.kdl"
    link "$DOTFILES/zed/settings.json"   "$HOME/.config/zed/settings.json"
    link "$DOTFILES/zed/keymap.json"     "$HOME/.config/zed/keymap.json"
    link "$DOTFILES/zed/themes/bubblegum/bubblegum+.json" \
         "$HOME/.config/zed/themes/bubblegum+.json"
    link "$DOTFILES/zed/themes/shhhed/shhhed.json" \
         "$HOME/.config/zed/themes/shhhed.json"
    link "$DOTFILES/zed/themes/milo/milo.json" \
         "$HOME/.config/zed/themes/milo.json"
    link "$DOTFILES/zed/themes/sway/sway.json" \
         "$HOME/.config/zed/themes/sway.json"
    link "$DOTFILES/zed/themes/apathy/apathy.json" \
         "$HOME/.config/zed/themes/apathy.json"
    link "$DOTFILES/zed/themes/milo/milo-light.json" \
         "$HOME/.config/zed/themes/milo-light.json"
    # desktop.json ("Desktop Dark"/"Desktop Light", what zed/settings.json uses)
    # is generated by sway/toggle-theme.sh; seed it so Zed has a theme on first run.
    run python3 "$DOTFILES/bash-scripts/make-zed-theme.py" bubblegum pink

    # dunst: layout is tracked; the active palette is a symlink that
    # sway/toggle-theme.sh flips between dark and light.
    link "$DOTFILES/dunst/dunstrc"          "$HOME/.config/dunst/dunstrc"
    link "$DOTFILES/dunst/colors-dark.conf" "$HOME/.config/dunst/dunstrc.d/10-colors.conf"

    # Seed the generated theme state (Bubblegum, dark, pink) that other configs
    # read: foot.ini includes ~/.local/state/foot/theme.ini (foot won't start
    # without it), rofi imports rofi-colors.rasi, btop loads themes/active.theme
    # and waybar imports accent.css. sway/toggle-theme.sh keeps them current and
    # re-applies the saved selection at every login. Existing choices are kept.
    if [ ! -e "$HOME/.local/state/foot/theme.ini" ]; then
        info "seeding generated theme state (Bubblegum, dark, pink)"
        if (( DRY_RUN )); then
            info "[dry-run] sway/apply-{foot,rofi,btop}-colors + waybar-accent"
        else
            mkdir -p "$HOME/.local/state/bubblegum"
            printf 'bubblegum\n' > "$HOME/.local/state/bubblegum/family"
            printf 'dark\n'      > "$HOME/.local/state/bubblegum/scheme"
            "$DOTFILES/sway/apply-foot-colors.sh" bubblegum dark pink
            "$DOTFILES/sway/apply-rofi-colors.sh" bubblegum pink
            "$DOTFILES/sway/apply-btop-theme.sh"  bubblegum
            "$DOTFILES/sway/waybar-accent.sh"     pink
        fi
    fi

    log "Linking themes, shell and tool configs"
    link "$DOTFILES/themes"                       "$HOME/.themes"
    link "$DOTFILES/zsh/zshrc"                    "$HOME/.zshrc"
    link "$DOTFILES/vim/vimrc"                    "$HOME/.vimrc"
    link "$DOTFILES/vim/colors"                   "$HOME/.vim/colors"
    link "$DOTFILES/ipython/profile_darren"       "$HOME/.ipython/profile_darren"
    link "$DOTFILES/SpeedCrunch/color-schemes"    "$HOME/.local/share/SpeedCrunch/color-schemes"

    # SpeedCrunch rewrites its ini constantly (window geometry etc.), so copy the
    # tracked one as a starting point instead of symlinking it.
    local sc="$HOME/.config/SpeedCrunch/SpeedCrunch.ini"
    if [ ! -e "$sc" ]; then
        info "seeding SpeedCrunch.ini from the repo (Bubblegum dark)"
        run mkdir -p "$(dirname "$sc")"
        run cp "$DOTFILES/SpeedCrunch/SpeedCrunch.ini" "$sc"
    fi

    log "Linking helper scripts into ~/.local/bin"
    local f
    for f in "$DOTFILES"/bash-scripts/*; do
        if [ -f "$f" ]; then
            link "$f" "$HOME/.local/bin/$(basename "$f")"
        fi
    done
}

configure_system() {
    log "System configuration"

    # Waybar camera switch (sway/camera-toggle.sh): allow loading/unloading the
    # uvcvideo driver without a password. Only these two exact commands.
    local rule=/etc/sudoers.d/camera-toggle
    if grep -qs '^0e$' /sys/bus/usb/devices/*/bInterfaceClass && ! sudo test -f "$rule"; then
        info "allowing passwordless 'modprobe [-r] uvcvideo' for the camera switch"
        if (( DRY_RUN )); then
            info "[dry-run] install $rule (checked with visudo)"
        else
            local tmp; tmp="$(mktemp)"
            printf '%s ALL=(root) NOPASSWD: /usr/bin/modprobe uvcvideo, /usr/bin/modprobe -r uvcvideo\n' "$USER" > "$tmp"
            if sudo visudo -cf "$tmp" >/dev/null; then
                sudo install -m 0440 -o root -g root "$tmp" "$rule"
            else
                warn "sudoers rule failed validation; camera switch will not work"
            fi
            rm -f "$tmp"
        fi
    fi

    # Laptop with a hybrid NVIDIA GPU and no proprietary driver: keep nouveau off
    # and let the kernel power the unbound GPU down. nouveau (GSP) can fail a
    # runtime suspend (-22), after which the GPU stays on and drains the battery.
    # An unbound PCI device keeps runtime PM disabled unless told otherwise, hence
    # the udev rule. Remove both files (and rebuild the initramfs) to undo.
    local nv_blacklist=/etc/modprobe.d/blacklist-nouveau.conf
    local nv_udev=/etc/udev/rules.d/80-nvidia-dgpu-runtime-pm.rules
    if compgen -G "/sys/class/power_supply/BAT*" >/dev/null \
       && lspci -nn 2>/dev/null | grep -qE '\[030[02]00\]: NVIDIA|NVIDIA.*\[10de:' \
       && ! rpm -q akmod-nvidia xorg-x11-drv-nvidia >/dev/null 2>&1 \
       && { [ ! -f "$nv_blacklist" ] || [ ! -f "$nv_udev" ]; }; then
        info "disabling nouveau and enabling runtime power management for the NVIDIA GPU"
        if (( DRY_RUN )); then
            info "[dry-run] install $nv_blacklist and $nv_udev, then rebuild the initramfs"
        else
            printf '# Installed by Dotfiles/install.sh: keep the hybrid NVIDIA GPU powered off.\nblacklist nouveau\n' \
                | sudo tee "$nv_blacklist" >/dev/null
            printf '# Installed by Dotfiles/install.sh: runtime PM for an NVIDIA GPU with no driver bound.\nACTION=="add", SUBSYSTEM=="pci", ATTR{vendor}=="0x10de", ATTR{class}=="0x03[02]*", ATTR{power/control}="auto"\n' \
                | sudo tee "$nv_udev" >/dev/null
            sudo dracut --force --regenerate-all || warn "initramfs rebuild failed; run: sudo dracut --force --regenerate-all"
            NEED_REBOOT=1
        fi
    fi

    # Default shell -> zsh
    if command -v zsh >/dev/null 2>&1; then
        local current; current="$(getent passwd "$USER" | cut -d: -f7)"
        if [ "$current" != "$(command -v zsh)" ]; then
            info "setting login shell to zsh"
            run sudo usermod -s "$(command -v zsh)" "$USER"
        fi
    fi

    # qutebrowser as default browser
    local qutebrowser_desktop=org.qutebrowser.qutebrowser.desktop
    if command -v xdg-settings >/dev/null 2>&1 && [ -f "/usr/share/applications/$qutebrowser_desktop" ]; then
        run xdg-settings set default-web-browser "$qutebrowser_desktop" || warn "could not set default browser"
        if command -v xdg-mime >/dev/null 2>&1; then
            for mime_type in x-scheme-handler/http x-scheme-handler/https text/html; do
                run xdg-mime default "$qutebrowser_desktop" "$mime_type" \
                    || warn "could not set qutebrowser for $mime_type"
            done
        fi
    fi

    # Bubblegum GTK/icon defaults (dark). Needs a running user session (dconf).
    if [ -n "${DBUS_SESSION_BUS_ADDRESS:-}" ] && command -v gsettings >/dev/null 2>&1; then
        run gsettings set org.gnome.desktop.interface gtk-theme    'Bubblegum'
        run gsettings set org.gnome.desktop.interface icon-theme   'Colloid-Bubblegum-Dark'
        run gsettings set org.gnome.desktop.interface color-scheme 'prefer-dark'
    else
        warn "No user D-Bus session; after logging into sway, run:"
        info "gsettings set org.gnome.desktop.interface gtk-theme 'Bubblegum'"
        info "gsettings set org.gnome.desktop.interface icon-theme 'Colloid-Bubblegum-Dark'"
        info "gsettings set org.gnome.desktop.interface color-scheme 'prefer-dark'"
    fi

    # Private dotfiles repo (aliases etc.). The URL is NOT stored here: pass it
    # via the environment, e.g.  PRIVATE_DOTFILES_REPO=git@github.com:you/repo.git ./install.sh
    local priv="$HOME/.config/private-dotfiles"
    if [ -d "$priv" ]; then
        info "private dotfiles already present"
    elif [ -n "${PRIVATE_DOTFILES_REPO:-}" ]; then
        run git clone "$PRIVATE_DOTFILES_REPO" "$priv" \
            || warn "could not clone private dotfiles (is your SSH key added to GitHub?)"
    else
        info "PRIVATE_DOTFILES_REPO not set; skipping private dotfiles"
    fi
}

post_notes() {
    cat <<'EOF'

==> Done. Remaining manual steps
    1. Log out and back in (sway was replaced by swayfx; zsh is now your login shell).
    2. Private setup (never stored in this repo):
         - git identity:   git config --global user.name  "..."
                           git config --global user.email "..."
         - SSH key:        ssh-keygen -t ed25519, add the .pub to GitHub
         - private repo:   PRIVATE_DOTFILES_REPO=<ssh url> ./install.sh --links-only
    3. Brave: load the Bubblegum theme from ~/.local/share/bubblegum/brave-theme
         (brave://extensions -> Developer mode -> Load unpacked). That directory is
         created by sway/toggle-theme.sh --apply (run at login) and follows dark/light.
    4. Wallpaper: green-tree-mist.jpg is copied to ~/Pictures/Wallpaper; add more
         there and pick with Mod+Shift+w.
    5. Remote desktop (desktop profile only): wayvnc listens on 127.0.0.1:5900. To reach it over an SSH
         tunnel, enable sshd yourself:  sudo systemctl enable --now sshd
EOF
    if (( NEED_REBOOT )); then
        echo "    6. Reboot: the NVIDIA GPU change (nouveau blacklist) takes effect after a restart."
    fi
}

# --- main -----------------------------------------------------------------------------
preflight
if (( ! LINKS_ONLY )); then
    setup_repos
    install_packages
    install_extras
fi
setup_links
configure_system
post_notes
