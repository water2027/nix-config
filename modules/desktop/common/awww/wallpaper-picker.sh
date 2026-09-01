#!/usr/bin/env bash

set -euo pipefail

wallpaper_dir="${WALLPAPER_DIR:-$HOME/Pictures/wallpaper}"
theme="${WALLPAPER_PICKER_THEME:-${XDG_CONFIG_HOME:-$HOME/.config}/rofi/wallpaper-picker.rasi}"

if [[ ! -d "$wallpaper_dir" ]]; then
  notify-send "没有找到壁纸"
  exit 0
fi

mapfile -d '' -t wallpapers < <(
  find "$wallpaper_dir" -type f \( -iname '*.jpg' -o -iname '*.jpeg' -o -iname '*.png' -o -iname '*.webp' -o -iname '*.gif' -o -iname '*.avif' \) -print0 | sort -z
)

if ((${#wallpapers[@]} == 0)); then
  notify-send "没有找到壁纸"
  exit 0
fi

if ! selected_index="$({
  for wallpaper in "${wallpapers[@]}"; do
    printf '%s\0icon\x1f%s\n' "$(basename "$wallpaper")" "$wallpaper"
  done
} | rofi -dmenu -i -show-icons -no-custom -format i -p 壁纸 -theme "$theme")"; then
  exit 0
fi

exec awww img "${wallpapers[selected_index]}" --transition-type random
