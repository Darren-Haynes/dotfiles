# Dotfiles

A Wayland-only **Fedora Sway** desktop and laptop setup, described entirely in files: compositor, bar, launcher, terminal, editors, prompts, notifications, GTK/icon themes, and a keyboard layout, all wearing one of five palettes, **Bubblegum**, **shhhed**, **Milo**, **Sway Spin**, or **Base16 Apathy**, each in dark and light with switchable accents. One idempotent script rebuilds it on a fresh machine.

The machine is used mostly as a **headless thin-client desktop**. Sway renders to a virtual output that `wayvnc` streams to a TigerVNC client on a Mac, so the setup is designed to feel right over a remote link: no Xwayland, keyboard-first window management, and a handful of small scripts that make tiling workflows one keypress.

| Dark | Light |
|---|---|
| ![Bubblegum dark](docs/screenshots/dark-theme.png) | ![Bubblegum light](docs/screenshots/light-theme.png) |

Both screenshots are the same workspace (Neovim, Thunar and a terminal) before and after pressing `Mod1+Shift+d`. Below is the rofi wallpaper picker:

![Wallpaper picker](docs/screenshots/wallpaper-picker.png)

---

## Highlights

- **One palette, everywhere.** Five theme families, Bubblegum, shhhed, Milo, Sway Spin and Base16 Apathy, each in dark and light, are implemented for GTK 3/4, the XDG file-chooser portal, Colloid-derived icon folders, sway borders, dunst, rofi, waybar, foot, btop, Zed, SpeedCrunch, Brave, qutebrowser, Vim and Neovim. Family, dark/light and accent switch independently and live.
- **One keypress flips the whole desktop** between dark and light, including icons, notifications, the file picker, and running Vim/Neovim sessions.
- **Remote-friendly and locked down.** `wayvnc` binds to `127.0.0.1` only and is reached through an SSH tunnel, and the SSH key is unlocked once per login session.
- **Wayland-only by design.** The install script avoids X11 packages and tools (`xsel`, `xclip`, X11 screenshot tools). `Xwayland` is present only because Fedora's sway config package hard-requires it.
- **Extends Fedora's sway config** instead of replacing it, so the stock bar and defaults keep working.
- **Safe, repeatable bootstrap.** `install.sh` supports `--dry-run`, never deletes (existing files are moved aside as `*.bak.<timestamp>`), and can be re-run at any time.
- **Public-repo hygiene.** No keys, tokens or personal identifiers. Private material lives in a separate repo that the installer clones only if you opt in.

---

## Architecture Overview

How a login becomes a working desktop:

```mermaid
flowchart TD
    LM[SDDM] -->|gcr-ssh-agent| S[sway + swayfx]
    S --> CFG["sway/config<br/>(extends Fedora's sway-config)"]
    CFG --> HOST["sway/host.conf<br/>(desktop or laptop profile)"]
    HOST -->|desktop| HO["HEADLESS-1 virtual output<br/>2240x1260"]
    HO --> VNC["wayvnc 127.0.0.1:5900"]
    VNC -.->|SSH tunnel| MAC[TigerVNC on macOS]
    HOST -->|laptop| LAP["swayidle, power-profile-auto.sh<br/>brightness, volume and mic keys"]
    CFG --> BAR[waybar]
    CFG --> WP["wallpaper-picker.sh --restore"]
    CFG --> KEY["ssh-add-login.sh<br/>(one rofi passphrase prompt per login)"]
    CFG --> BOOT["foot-main, Brave, Zed<br/>assigned to workspaces 1-3"]
    CFG --> CLIP["wl-paste | cliphist<br/>clipboard history"]
```

How a theme change (`Mod1+Shift+d` dark/light, `Mod1+Shift+t` family, `Mod1+Shift+a` accent) propagates:

```mermaid
flowchart LR
    K["Mod1+Shift+d / t / a"] --> T[sway/toggle-theme.sh]
    PAL["bash-scripts/theme-palette.sh<br/>one palette for every family"] -.-> T
    T --> G["gsettings<br/>gtk-theme, icon-theme, color-scheme"]
    T --> S["sway borders, waybar, rofi<br/>generated colour files"]
    T --> D["dunst colors<br/>generated + reload"]
    T --> E["GTK_THEME env<br/>systemd + dbus"]
    E --> P["restart xdg-desktop-portal-gtk<br/>(file picker follows)"]
    T --> V["Vim / Neovim<br/>live switch (SIGUSR1 / state-file poll)"]
    T --> F["foot terminals<br/>OSC colours to running ttys"]
    T --> Z["Zed + btop<br/>hot-reloaded theme"]
    T --> B["Brave theme directory<br/>(applies on next start)"]
    T --> Q["qutebrowser colours<br/>(generated file + live :config-source)"]
    T --> N["themed notification"]
```

#### Theme families

`bash-scripts/theme-palette.sh` is the single source of colours. A selection is three independent axes, each remembered separately (`~/.local/state/bubblegum/`):

| Axis | Values | Switch |
|---|---|---|
| Family | Bubblegum, shhhed, Milo, Sway Spin, Base16 Apathy | `Mod1+Shift+t` (or `toggle-theme.sh --family NAME`) |
| Variant | dark, light | `Mod1+Shift+d` |
| Accent | Bubblegum: pink, blue, green, mono. shhhed: green, blue, rose, mono. Milo: teal, blue, rose, mono. Sway Spin: blue, mono. Base16 Apathy: teal, blue, mono | `Mod1+Shift+a` (or `--accent NAME`) |

Each family keeps its own last accent, so flipping between them restores both. The GTK themes in `themes/` are hand-written for Bubblegum only; every other combination is generated from them by recolouring each palette role (`make-theme-accents.sh`), and the folder icons by swapping Colloid's one highlight colour (`make-theme-icons.sh`). The shhhed and Milo colours come from the Zed themes in `zed/themes/shhhed/` and `zed/themes/milo/`; Sway Spin follows Fedora's stock slate, white, blue and status-colour palette; Base16 Apathy follows its standard deep-green palette.

### Window workflow

`foot-main` is a named terminal (`app-id=foot-main`) that several scripts rely on as the "home" terminal on workspace 1. The scripts keep it alive and put it where it belongs:

| Script | Behaviour |
|---|---|
| `open-terminal.sh` (`Mod+Return`) | On workspace 1: pull an existing `foot-main` home, or create it. Elsewhere: a normal terminal. |
| `ensure-foot-main.sh` | Creates `foot-main` if it is missing; used by the split scripts. |
| `foot-zed-split.sh`, `foot-brave-split.sh`, `zed-brave-split.sh` | Toggle a two-app side-by-side "focus" workspace (9) and send the apps home on the second press. |
| `sway-dynamic-pair.sh` | Rofi menu that pairs any two open apps into the split workspace. |
| `toggle-titlebars.sh` | Show or hide tab titlebars while staying in a tabbed layout. |
| `wallpaper-picker.sh` | Rofi thumbnail grid (ImageMagick thumbnails, cached) that applies and persists a wallpaper. |
| `screen-recorder-toggle.sh` | Start/stop `wf-recorder`. |
| `btop-scratchpad.sh` | Show the running btop scratchpad, or start it; bound to the waybar cpu, memory and temperature clicks. |
| `wifi-menu.sh` | Rofi and `nmcli` Wi-Fi picker (waybar network left click). |

### Host profiles

`sway/config` ends with `include ~/Dotfiles/sway/host.conf`. `install.sh` symlinks that untracked file to `sway/hosts/laptop.conf` when a battery is present, otherwise `sway/hosts/desktop.conf`; set `HOST_PROFILE=laptop|desktop` to override. The desktop profile creates the headless output, starts `wayvnc` and pins workspaces to it. The laptop profile adds touchpad and keyboard options, brightness/volume/mic keys, idle lock and suspend (`idle-suspend.sh`), automatic power profiles (`power-profile-auto.sh`) and a waybar camera on/off toggle (`camera-toggle.sh`, which installs a narrow sudoers rule for `modprobe uvcvideo`).

### Screenshots

`Print` copies the focused output to the clipboard, `Shift+Print` an area, `Ctrl+Print` the active window. Add `Super` to save a timestamped PNG to `~/Pictures/Screenshots` instead.

---

## Key Technical Decisions

| Decision | Why |
|---|---|
| **swayfx** (sway fork) | Same config and IPC as sway, plus blur, rounded corners and shadows. Installed with `--allowerasing` because it replaces stock sway. |
| **Extend, don't replace, Fedora's sway config** | The spin's stock bar, session units and defaults stay intact; local config layers on top. |
| **Headless output + wayvnc (desktop profile)** | A fixed, known-size virtual display means a consistent layout no matter which client connects. |
| **VNC on loopback, reached over SSH** | The remote display is never exposed on the network; authentication and encryption are left to SSH. |
| **Plain files, no framework** | Symlinks and shell scripts only. Easy to audit, nothing to update, and trivial to reason about. |
| **foot over heavier terminals** | Fast, Wayland-native, small config; named windows via `--app-id` make it scriptable from sway. |
| **Pure prompt, no oh-my-zsh** | Fast startup. The zsh config is a handful of sourced files. |
| **GNOME `color-scheme` as the source of truth** | GTK apps, portals, Vim and Neovim all already understand it, so the toggle needs no custom IPC. |
| **Colloid icons recoloured by script** | `make-theme-icons.sh` rebuilds every family/accent's folder colours from the upstream theme, so there is no forked icon theme to maintain. |
| **Seed, don't symlink, SpeedCrunch's ini** | The app rewrites its settings constantly; a tracked copy seeds fresh installs without dirtying the repo. |
| **Dependency-free Vim/Neovim colourschemes** | Plain `highlight` definitions with dark and light palettes; no plugin manager needed. |

---

## Project Structure

```text
Dotfiles/
├── install.sh              # idempotent Fedora 45 Sway bootstrap (--dry-run, --links-only)
├── sway/                   # sway(fx) config and helper scripts (see table above)
├── waybar/                 # bar config and stylesheet
├── foot/                   # terminal config (colors-<family>.ini palettes)
├── rofi/                   # launcher theme (bubblegum.rasi, accent via generated import)
├── dunst/                  # notification daemon: layout + dark/light colour files
├── themes/                 # source GTK 3/4 themes: "Bubblegum" and "Bubblegum Light" (other themes are generated)
├── icons/                  # icons used by notifications and launchers
├── wallpapers/             # bundled wallpaper(s), copied to ~/Pictures/Wallpaper
├── docs/screenshots/       # README images
├── nvim/                   # Neovim: init.lua + neovim-bubblegum colourscheme (both families)
├── vim/                    # Vim: vimrc + colourscheme (both families)
├── zsh/                    # zshrc and shell functions (vault helpers, ssh agent)
├── aliases                 # shell aliases
├── bash-scripts/           # utilities linked into ~/.local/bin (clip, bw-get, icon builder, ...)
├── btop/  yazi/  zellij/   # TUI tool configs (btop has a theme per family)
├── zed/                    # Zed settings, keymap, Bubblegum, shhhed and Milo themes
├── brave/                  # Brave browser themes per family (load unpacked)
├── swappy/                 # screenshot annotation config
├── qutebrowser/            # qutebrowser config (linked to ~/.config/qutebrowser)
├── SpeedCrunch/            # calculator colour schemes and seed settings
├── ipython/                # IPython profile
├── glove80/                # Glove80 (ZMK) keyboard layout, keymap and firmware
└── gnome/ linux/ wezterm/ spaceship/
                            # legacy material from earlier setups, kept for reference
```

### Notable scripts in `bash-scripts/`

| Script | Purpose |
|---|---|
| `clip` | Copy stdin to the clipboard with `wl-copy` on Wayland or `xsel`/`xclip` on X11. The `copy` alias and Bitwarden helpers use it. |
| `theme-palette.sh` | The palette library every theme script sources: families, accents, colour roles, theme names. |
| `make-theme-icons.sh` | Builds recoloured copies of the Colloid icon themes for each family and accent. |
| `make-theme-accents.sh` | Generates the GTK and icon themes for every accent and for the shhhed and Milo families. |
| `make-zed-theme.py` | Builds the "Desktop Dark" / "Desktop Light" Zed themes for the active family and accent. |
| `bw-get`, `cb-clear` | Bitwarden CLI helper and clipboard clearing. |
| `toggle_gaps_sway.sh` | Toggle inner/outer gaps. |

### Key bindings (excerpt)

`Mod` is Super. The "hyper" chord is `Ctrl+Alt+Super`.

| Keys | Action |
|---|---|
| `Mod+Return` / `Mod+d` | Terminal (smart `foot-main`) / launcher |
| `Mod+h/j/k/l` | Focus left/down/up/right |
| `Mod+b`, `Mod+v`, `Mod+w`, `Mod+s`, `Mod+e` | Split horizontal, split vertical, tabbed, stacking, toggle split |
| `Mod+Shift+Return`, `Mod+f`, `Mod+t` | Fullscreen scratchpads: btop, yazi, terminal |
| `Hyper+t`, `Hyper+a`, `Hyper+z`, `Mod+Shift+z` | Foot+Zed, Foot+Brave and Zed+Brave splits, dynamic pair menu |
| `Mod1+Shift+d` | Toggle dark / light |
| `Mod1+Shift+t` | Pick the theme family (Bubblegum / shhhed / Milo / Sway Spin / Base16 Apathy) from a rofi menu |
| `Mod1+Shift+a` | Pick the accent colour for the current family from a rofi menu |
| `Mod+Shift+w` | Wallpaper picker |
| `Mod+c` | Clipboard history (cliphist + rofi) |
| `Mod+Shift+o` | OCR a screen region to the clipboard |
| `Ctrl+Mod+a/s/w` | Screenshots via grimshot (area, output, window); add `Shift` to annotate in swappy |
| `Mod+Shift+r` | Toggle screen recording |

See `sway/config` for the complete list.

---

## Quality Highlights

- **Idempotent installer.** Re-running reports `ok` for links already in place and changes nothing. Every step is skipped when its result already exists.
- **Dry run.** `./install.sh --dry-run` prints every action without touching the system.
- **Non-destructive.** Anything that would be overwritten is renamed to `<name>.bak.<timestamp>`.
- **Verified in isolation.** The link phase was exercised against a throwaway `$HOME`: all links created correctly, a second run made zero changes, backups worked, and the zsh prompt and aliases loaded. The package list was checked against the Fedora 45 repositories, and a full run was done on a fresh Fedora 45 Sway spin laptop.
- **Behaviour tested, not assumed.** Helper scripts (terminal handling, vault locking, theme toggle, the foot+Zed split) were exercised against a live sway session, including failure paths such as a missing `foot-main`, a busy vault and stale aliases.
- **Secrets stay out.** The installer has no credentials. Git identity, SSH keys and private aliases are handled outside the repo; the SSH key is loaded once per login through a rofi passphrase prompt, never stored.
- **Shell syntax checked.** `bash -n` on the installer and scripts; the zsh config is sourced in a clean interactive shell as a smoke test.

---

## Getting Started

> Target: a fresh **Fedora 45 Sway spin**, run as a normal user. The repo must live at `~/Dotfiles`.

```bash
git clone https://github.com/Darren-Haynes/dotfiles.git ~/Dotfiles
cd ~/Dotfiles

./install.sh --dry-run      # review what will happen
./install.sh                # install packages, apps, and create symlinks
./install.sh --links-only   # only (re)create symlinks/config, no installs
```

What it does, in order:

1. Enables repositories (RPM Fusion, selected COPRs, Brave) and installs `swayfx`, the CLI/TUI tools, the Sway session pieces (waybar, foot, rofi, dunst, grim/slurp/swappy, wf-recorder, wayvnc, ...), Neovim, the .NET SDK (for C# with OmniSharp via Mason, which downloads on first launch), fonts, Brave, and qutebrowser.
2. Adds Flathub (Bitwarden and Anki flatpaks), the Zed editor, the Pure prompt, and the Colloid icon theme (then recolours it for each theme family).
3. Symlinks configs into `~/.config`, `~/.themes`, `~/.vimrc`, `~/.zshrc` and helper scripts into `~/.local/bin`.
4. Sets zsh as the login shell, qutebrowser as the default browser, and the Bubblegum GTK/icon defaults (switch families afterwards with `Mod1+Shift+t`).

After it finishes, log out and back in. The script prints the remaining manual steps:

- **Git identity and SSH key** (keep these private; generate with `ssh-keygen -t ed25519` and add the public key to GitHub).
- **Optional private dotfiles:** set `PRIVATE_DOTFILES_REPO=<ssh url>` and re-run with `--links-only` to clone a separate private repo (private aliases, etc.).
- **Brave theme:** load `~/.local/share/bubblegum/brave-theme` via `brave://extensions` (Developer mode, Load unpacked). The directory is generated from `brave/brave-theme-<family>` (dark and light manifests) and follows the theme toggle; a running Brave picks up the change on its next start, or when you press Reload on its card in `brave://extensions`.
- **Remote desktop (desktop profile only):** `wayvnc` listens on `127.0.0.1:5900`; enable `sshd` yourself if you want to reach it through an SSH tunnel.

### Using the pieces on their own

Everything is plain files, so you can take just what you want:

- **Neovim:** `ln -s ~/Dotfiles/nvim ~/.config/nvim`
- **Vim:** `ln -s ~/Dotfiles/vim/vimrc ~/.vimrc && ln -s ~/Dotfiles/vim/colors ~/.vim/colors`
- **GTK theme:** `ln -s ~/Dotfiles/themes ~/.themes`, then `gsettings set org.gnome.desktop.interface gtk-theme 'Bubblegum'`

---

## Branches

`master` tracks the current Fedora Sway setup. The earlier GNOME-based setup lives on the `gnome` branch.

---

## License

Personal configuration, shared for reference and inspiration. Third-party themes and icons (for example Colloid, and the Milo Zed theme in `zed/themes/milo/`) remain under their own licences.
