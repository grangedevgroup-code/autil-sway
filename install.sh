#!/usr/bin/env bash
# Installs the autil-sway packages and config files for the current user.

set -euo pipefail

REPO_URL="${AUTIL_SWAY_REPO:-https://github.com/grangedevgroup-code/autil-sway}"
CONFIG_HOME="${XDG_CONFIG_HOME:-$HOME/.config}"
DATA_HOME="${XDG_DATA_HOME:-$HOME/.local/share}"
BACKUP_ROOT="$CONFIG_HOME/autil-sway-backup"
COMPONENTS=(sway waybar foot mako wofi swaylock swaynag)

INSTALL_PACKAGES=1

say() { printf '\033[1;34m::\033[0m %s\n' "$*"; }
warn() { printf '\033[1;33m!!\033[0m %s\n' "$*" >&2; }
die() { printf '\033[1;31mxx\033[0m %s\n' "$*" >&2; exit 1; }

usage() {
    cat <<EOF
Usage: install.sh [--no-packages]

  --no-packages   Only install the config files, skip the package manager.
  -h, --help      Show this help.
EOF
}

ARGS=("$@")
for arg in "$@"; do
    case "$arg" in
        --no-packages) INSTALL_PACKAGES=0 ;;
        -h|--help) usage; exit 0 ;;
        *) usage; die "Unknown option: $arg" ;;
    esac
done

[ "$(id -u)" -ne 0 ] || die "Run this as your normal user, not root. It asks for sudo when it needs it."

is_repo() {
    [ -f "$1/install.sh" ] && [ -f "$1/.config/sway/config" ] && [ -f "$1/assets/wallpaper.png" ] && [ -d "$1/scripts" ]
}

# Uses the repo this script lives in, or fetches it when the script was piped from curl.
SRC_DIR=""
if [ -n "${BASH_SOURCE[0]:-}" ] && [ -f "${BASH_SOURCE[0]}" ]; then
    SRC_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
fi
if [ -z "$SRC_DIR" ] || ! is_repo "$SRC_DIR"; then
    dest="$DATA_HOME/autil-sway"
    say "Fetching autil-sway into $dest"
    mkdir -p "$DATA_HOME"
    if [ -d "$dest/.git" ] && command -v git >/dev/null 2>&1; then
        git -C "$dest" pull --ff-only --quiet
    elif command -v git >/dev/null 2>&1; then
        rm -rf "$dest"
        git clone --depth 1 --quiet "$REPO_URL" "$dest"
    else
        rm -rf "$dest"
        mkdir -p "$dest"
        curl -fsSL "$REPO_URL/archive/refs/heads/main.tar.gz" | tar -xz -C "$dest" --strip-components 1
    fi
    is_repo "$dest" || die "Download of $REPO_URL failed"
    exec bash "$dest/install.sh" "${ARGS[@]}"
fi

SUDO=""
if command -v sudo >/dev/null 2>&1; then
    SUDO="sudo"
fi

# Installs a package list in one go, then one at a time if the batch fails.
install_list() {
    local cmd=("$@")
    local n=${#cmd[@]}
    local base=("${cmd[@]:0:$((n - ${#PKGS[@]}))}")
    if "${cmd[@]}"; then
        return 0
    fi
    warn "Batch install failed, trying packages one by one"
    local missing=()
    local p
    for p in "${PKGS[@]}"; do
        "${base[@]}" "$p" >/dev/null 2>&1 || missing+=("$p")
    done
    if [ ${#missing[@]} -gt 0 ]; then
        warn "Could not install: ${missing[*]}"
    fi
}

install_packages() {
    if [ -e /run/ostree-booted ]; then
        warn "Atomic system detected, so packages are not layered automatically."
        warn "Add anything listed as missing below with rpm-ostree install, then reboot."
        return
    fi

    [ -r /etc/os-release ] || { warn "Unknown distribution, skipping packages"; return; }
    # shellcheck disable=SC1091
    . /etc/os-release
    local ids=" ${ID:-} ${ID_LIKE:-} "
    local common=(sway swaybg swayidle swaylock waybar foot mako wofi grim slurp wl-clipboard jq
        brightnessctl playerctl pavucontrol blueman bluez xdg-desktop-portal-wlr xdg-desktop-portal-gtk
        thunar gvfs tumbler imv mpv wdisplays gnome-keyring upower xdg-user-dirs xdg-utils)

    if command -v dnf >/dev/null 2>&1 && [[ $ids == *" fedora "* || $ids == *" rhel "* ]]; then
        PKGS=("${common[@]}" pulseaudio-utils network-manager-applet NetworkManager-tui lxpolkit
            jetbrains-mono-fonts-all libnotify xorg-x11-server-Xwayland
            adwaita-cursor-theme google-noto-color-emoji-fonts clipman)
        command -v powerprofilesctl >/dev/null 2>&1 || PKGS+=(tuned-ppd)
        command -v firefox >/dev/null 2>&1 || PKGS+=(firefox)
        say "Installing packages with dnf"
        install_list $SUDO dnf install -y "${PKGS[@]}"
    elif command -v pacman >/dev/null 2>&1 && [[ $ids == *" arch "* ]]; then
        PKGS=("${common[@]}" libpulse network-manager-applet polkit-gnome ttf-jetbrains-mono libnotify
            xorg-xwayland bluez-utils adwaita-cursors noto-fonts-emoji cliphist)
        command -v powerprofilesctl >/dev/null 2>&1 || PKGS+=(power-profiles-daemon)
        command -v firefox >/dev/null 2>&1 || PKGS+=(firefox)
        say "Updating the system and installing packages with pacman"
        install_list $SUDO pacman -Syu --needed --noconfirm "${PKGS[@]}"
    elif command -v apt-get >/dev/null 2>&1 && [[ $ids == *" debian "* || $ids == *" ubuntu "* ]]; then
        PKGS=("${common[@]/mako/mako-notifier}" pulseaudio-utils network-manager-gnome lxpolkit
            fonts-jetbrains-mono libnotify-bin xwayland adwaita-icon-theme fonts-noto-color-emoji cliphist)
        command -v powerprofilesctl >/dev/null 2>&1 || PKGS+=(power-profiles-daemon)
        if ! command -v firefox >/dev/null 2>&1 && ! command -v firefox-esr >/dev/null 2>&1; then
            if [ "${ID:-}" = debian ]; then PKGS+=(firefox-esr); else PKGS+=(firefox); fi
        fi
        say "Installing packages with apt"
        $SUDO apt-get update -qq
        install_list $SUDO env DEBIAN_FRONTEND=noninteractive apt-get install -y -qq "${PKGS[@]}"
    elif command -v zypper >/dev/null 2>&1 && [[ $ids == *" suse "* || $ids == *" opensuse "* ]]; then
        PKGS=("${common[@]}" pulseaudio-utils NetworkManager-applet polkit-gnome jetbrains-mono-fonts
            libnotify-tools xwayland adwaita-icon-theme noto-coloremoji-fonts cliphist swaynag)
        command -v powerprofilesctl >/dev/null 2>&1 || PKGS+=(power-profiles-daemon)
        command -v firefox >/dev/null 2>&1 || PKGS+=(MozillaFirefox)
        say "Installing packages with zypper"
        $SUDO zypper --non-interactive refresh >/dev/null || warn "zypper refresh failed"
        install_list $SUDO zypper --non-interactive install "${PKGS[@]}"
    else
        warn "No supported package manager found (dnf, pacman, apt, zypper). Install the packages listed in the README yourself."
        return
    fi

    if [ -d /run/systemd/system ]; then
        local unit
        for unit in power-profiles-daemon tuned tuned-ppd; do
            if systemctl list-unit-files "$unit.service" 2>/dev/null | grep -q "^$unit.service"; then
                $SUDO systemctl enable --now "$unit.service" >/dev/null 2>&1 || warn "Could not start $unit"
            fi
        done
        if [ -d /sys/class/bluetooth ] && [ -n "$(ls -A /sys/class/bluetooth 2>/dev/null)" ]; then
            $SUDO systemctl enable --now bluetooth.service >/dev/null 2>&1 || warn "Could not start bluetooth"
        fi
    fi
}

install_configs() {
    local backup c
    backup="$BACKUP_ROOT/$(date +%Y%m%d-%H%M%S-%N)"
    mkdir -p "$backup"

    for c in "${COMPONENTS[@]}"; do
        if [ -e "$CONFIG_HOME/$c" ] || [ -L "$CONFIG_HOME/$c" ]; then
            mv "$CONFIG_HOME/$c" "$backup/$c"
        fi
        cp -r "$SRC_DIR/.config/$c" "$CONFIG_HOME/$c"
    done

    if [ -d "$backup/sway/config.d" ]; then
        cp -r "$backup/sway/config.d" "$CONFIG_HOME/sway/config.d"
    fi

    mkdir -p "$CONFIG_HOME/sway/scripts"
    cp "$SRC_DIR"/scripts/* "$CONFIG_HOME/sway/scripts/"
    chmod +x "$CONFIG_HOME/sway/scripts/"*
    cp "$SRC_DIR/assets/wallpaper.png" "$SRC_DIR/assets/wallpaper.svg" "$CONFIG_HOME/sway/"
    sed -i "s|@CONFIG_HOME@|$CONFIG_HOME|g" "$CONFIG_HOME/swaylock/config"

    local fonts="$DATA_HOME/fonts/autil-sway"
    mkdir -p "$fonts"
    cp "$SRC_DIR"/assets/fonts/* "$fonts/"
    if command -v fc-cache >/dev/null 2>&1; then
        fc-cache -f "$fonts" >/dev/null 2>&1 || true
    fi

    if rmdir "$backup" 2>/dev/null; then
        rmdir "$BACKUP_ROOT" 2>/dev/null || true
    else
        say "Old configs moved to $backup"
    fi
}

# Picks the foot color section name that the installed foot accepts.
fix_foot_colors() {
    local ini="$CONFIG_HOME/foot/foot.ini"
    command -v foot >/dev/null 2>&1 || return 0
    foot --check-config -c "$ini" >/dev/null 2>&1 && return 0
    if grep -q '^\[colors-dark\]$' "$ini"; then
        sed -i 's/^\[colors-dark\]$/[colors]/' "$ini"
    else
        sed -i 's/^\[colors\]$/[colors-dark]/' "$ini"
    fi
    foot --check-config -c "$ini" >/dev/null 2>&1 || warn "foot reports a problem with $ini"
}

check_commands() {
    local missing=() cmd
    for cmd in sway waybar foot mako wofi swaylock swayidle swaybg grim slurp; do
        command -v "$cmd" >/dev/null 2>&1 || missing+=("$cmd")
    done
    if [ ${#missing[@]} -gt 0 ]; then
        warn "Still missing: ${missing[*]}"
    fi
}

mkdir -p "$CONFIG_HOME"
if [ "$INSTALL_PACKAGES" -eq 1 ]; then
    install_packages
fi
install_configs
fix_foot_colors
check_commands

if [ -n "${SWAYSOCK:-}" ] && command -v swaymsg >/dev/null 2>&1; then
    swaymsg reload >/dev/null 2>&1 || true
    makoctl reload >/dev/null 2>&1 || true
    say "Reloaded the running sway session"
else
    say "Done. Log out and pick Sway at the login screen, or run 'sway' from a TTY."
fi
