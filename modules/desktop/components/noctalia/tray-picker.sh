# Show the StatusNotifierItems (system tray entries) in the Noctalia launcher
# and activate the selected one, i.e. the keyboard equivalent of clicking the
# tray icon. Falls back to a silent no-op when no tray host is running.

set -eu

watcher=org.kde.StatusNotifierWatcher

items=$(busctl --user get-property "$watcher" /StatusNotifierWatcher "$watcher" \
  RegisteredStatusNotifierItems 2>/dev/null || true)

labels=()
targets=()

while IFS= read -r item; do
  target=${item%%/*}
  id=$(busctl --user get-property "$target" /StatusNotifierItem \
    org.kde.StatusNotifierItem Id 2>/dev/null | cut -d'"' -f2 || true)
  [ -n "$id" ] || continue

  title=$(busctl --user get-property "$target" /StatusNotifierItem \
    org.kde.StatusNotifierItem Title 2>/dev/null | cut -d'"' -f2 || true)
  status=$(busctl --user get-property "$target" /StatusNotifierItem \
    org.kde.StatusNotifierItem Status 2>/dev/null | cut -d'"' -f2 || true)

  label=${title:-$id}
  if [ "$status" = NeedsAttention ]; then
    label="● $label"
  fi

  labels+=("$label")
  targets+=("$target")
done < <(printf '%s\n' "$items" | grep -o '"[^"]*"' | tr -d '"')

[ "${#labels[@]}" -gt 0 ] || exit 0

choice=$(printf '%s\n' "${labels[@]}" | noctalia dmenu -p "托盘") || exit 0
[ -n "$choice" ] || exit 0

for index in "${!labels[@]}"; do
  if [ "${labels[$index]}" = "$choice" ]; then
    busctl --user call "${targets[$index]}" /StatusNotifierItem \
      org.kde.StatusNotifierItem Activate ii 0 0
    break
  fi
done
