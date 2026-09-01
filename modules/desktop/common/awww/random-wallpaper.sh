#!/usr/bin/env bash

set -euo pipefail

wallpaper_dir="${WALLPAPER_DIR:-$HOME/Pictures/wallpaper}"

if [[ ! -d "$wallpaper_dir" ]]; then
  notify-send "没有找到壁纸"
  exit 0
fi

mapfile -d '' -t wallpapers < <(
  find "$wallpaper_dir" -type f \( -iname '*.jpg' -o -iname '*.jpeg' -o -iname '*.png' -o -iname '*.webp' -o -iname '*.gif' -o -iname '*.avif' \) -print0
)

if ((${#wallpapers[@]} == 0)); then
  notify-send "没有找到壁纸"
  exit 0
fi

wallpaper="${wallpapers[RANDOM % ${#wallpapers[@]}]}"
exec awww img "$wallpaper" --transition-type random
