#!/usr/bin/env bash
# Backlight brightness. Emits empty text when no backlight device exists,
# so the module disappears on desktops and on laptops without a panel.
set -u
DIR="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)"
. "$DIR/lib.sh"

device=""
for d in /sys/class/backlight/*; do
  [ -d "$d" ] || continue
  device="$d"
  break
done

if [ -z "${device:-}" ]; then
  json_empty
  exit 0
fi

raw="$(cat "$device/brightness" 2>/dev/null)" || { json_empty; exit 0; }
max="$(cat "$device/max_brightness" 2>/dev/null)" || { json_empty; exit 0; }

case "$raw" in ''|*[!0-9]*) json_empty; exit 0 ;; esac
case "$max" in ''|*[!0-9]*|0) json_empty; exit 0 ;; esac

pct=$(( (raw * 100 + max / 2) / max ))

if [ "$pct" -le 50 ]; then
  icon=$'\uF0EB'
else
  icon=$'\uF185'
fi

name="$(basename "$device")"
tooltip="Backlight: <b>${pct}%</b>"
tooltip+=$'\n'"Device: $name"
tooltip+=$'\n\nScroll: adjust brightness'
tooltip+=$'\nLeft click: 50%   ·   Right click: 100%'

json_out --text "$icon ${pct}%" --tooltip "$tooltip" --percentage "$pct"
