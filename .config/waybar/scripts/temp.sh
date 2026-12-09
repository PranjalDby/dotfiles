#!/usr/bin/env bash
# CPU temperature, auto-detected from lm-sensors or thermal zones.
set -u
DIR="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)"
. "$DIR/lib.sh"

temp=""
label="CPU"

if command -v sensors >/dev/null 2>&1; then
  out="$(sensors -j 2>/dev/null)" || out=""
  if [ -n "$out" ] && command -v jq >/dev/null 2>&1; then
    read -r temp label < <(
      printf '%s' "$out" | jq -r '
        [ .[] | objects | to_entries[]
          | select(.key | test("^(Tctl|Tdie|Package id 0|CPU|edge)$"))
          | { label: .key, value: (.value | objects | to_entries[]
              | select(.key | test("_input$")) | .value) }
          | select(.value | type == "number")
        ] | if length == 0 then empty
            else max_by(.value) | "\(.value) \(.label)" end
      ' 2>/dev/null
    ) || true
  fi
fi

# Fallback: hottest thermal zone.
if [ -z "${temp:-}" ]; then
  for z in /sys/class/thermal/thermal_zone*/temp; do
    [ -r "$z" ] || continue
    v="$(cat "$z" 2>/dev/null)" || continue
    case "$v" in ''|*[!0-9]*) continue ;; esac
    c=$(( v / 1000 ))
    if [ -z "${temp:-}" ] || [ "$c" -gt "${temp%%.*}" ]; then
      temp="$c"
      label="Thermal zone"
    fi
  done
fi

[ -n "${temp:-}" ] || { json_empty; exit 0; }

# Round to a whole degree.
temp_int="$(printf '%.0f' "$temp" 2>/dev/null)" || temp_int="${temp%%.*}"
case "$temp_int" in ''|*[!0-9-]*) json_empty; exit 0 ;; esac

cls=""
if [ "$temp_int" -ge 85 ]; then
  cls="critical"
elif [ "$temp_int" -ge 75 ]; then
  cls="warning"
fi

tooltip="<b>${temp_int}°C</b> · $label"
tooltip+=$'\n'"Warning ≥ 75°C · Critical ≥ 85°C"

icon=$'\uF2C7'
json_out --text "$icon ${temp_int}°C" --tooltip "$tooltip" --class "$cls" --percentage "$temp_int"
