#!/usr/bin/env bash

set -euo pipefail

attempts="${AWWW_READY_ATTEMPTS:-50}"
interval="${AWWW_READY_INTERVAL:-0.1}"
random_wallpaper="${RANDOM_WALLPAPER_COMMAND:-random-wallpaper}"

for ((attempt = 1; attempt <= attempts; attempt++)); do
  if awww query >/dev/null 2>&1; then
    exec "$random_wallpaper"
  fi
  if ((attempt < attempts)); then
    sleep "$interval"
  fi
done

notify-send "awww daemon 未就绪"
exit 1
