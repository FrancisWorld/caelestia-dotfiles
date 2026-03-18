#!/usr/bin/env bash
set -euo pipefail

files=(
    "$HOME/.config/hypr/custom/keybinds.conf"
    "$HOME/.config/hypr/hyprland/keybinds.conf"
)

for file in "${files[@]}"; do
    xdg-open "$file" >/dev/null 2>&1 &
done
