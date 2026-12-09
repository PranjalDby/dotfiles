#!/usr/bin/env bash
# Pending official-repository updates. Hidden when the count is zero.
set -u
DIR="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)"
. "$DIR/lib.sh"

if [ "${1:-}" = "--update" ]; then
  if ! run_in_terminal bash -lc \
    'sudo pacman -Syu; pkill -RTMIN+10 waybar 2>/dev/null; printf "\nDone. Press Enter to close..."; read -r _'; then
    notify "System update" "No terminal emulator found. Run: sudo pacman -Syu"
  fi
  exit 0
fi

out=""
if command -v checkupdates >/dev/null 2>&1; then
  out="$(checkupdates 2>/dev/null)" || true
fi

# Fall back to pacman if checkupdates is missing or the sync database is stale.
if [ -z "$out" ] && command -v pacman >/dev/null 2>&1; then
  out="$(pacman -Qu 2>/dev/null)" || true
fi

out="$(printf '%s\n' "$out" | sed '/^[[:space:]]*$/d')"
count=0
[ -n "$out" ] && count="$(printf '%s\n' "$out" | wc -l)"

if [ "$count" -eq 0 ]; then
  json_empty
  exit 0
fi

tooltip="<b>$count package update(s) available</b>"
tooltip+=$'\n'
# Keep the tooltip readable; the full list is still available with pacman.
tooltip+="$(printf '%s\n' "$out" | head -n 20 | sed 's/&/\&amp;/g; s/</\&lt;/g; s/>/\&gt;/g')"
if [ "$count" -gt 20 ]; then
  tooltip+=$'\n'"… and $((count - 20)) more"
fi
tooltip+=$'\n\nLeft click: run sudo pacman -Syu'

icon=$'\uF019'
json_out --text "$icon ${count}" --tooltip "$tooltip" --class "updates" --percentage "$count"
