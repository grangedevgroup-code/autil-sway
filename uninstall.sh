#!/usr/bin/env bash
# Removes the autil-sway configs and restores the newest backup if there is one.

set -euo pipefail

CONFIG_HOME="${XDG_CONFIG_HOME:-$HOME/.config}"
BACKUP_ROOT="$CONFIG_HOME/autil-sway-backup"
COMPONENTS=(sway waybar foot mako wofi swaylock swaynag)

latest=""
if [ -d "$BACKUP_ROOT" ]; then
    latest="$(find "$BACKUP_ROOT" -mindepth 1 -maxdepth 1 -type d | sort | tail -n 1)"
fi

for c in "${COMPONENTS[@]}"; do
    rm -rf "${CONFIG_HOME:?}/$c"
    if [ -n "$latest" ] && { [ -e "$latest/$c" ] || [ -L "$latest/$c" ]; }; then
        cp -a "$latest/$c" "$CONFIG_HOME/$c"
    fi
done

rm -rf "${XDG_DATA_HOME:-$HOME/.local/share}/fonts/autil-sway"

if [ -n "$latest" ]; then
    echo "Restored configs from $latest"
else
    echo "Removed autil-sway configs. No backup was found, so sway will use its default config."
fi
echo "Packages were left installed."
