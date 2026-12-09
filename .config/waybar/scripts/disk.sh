#!/usr/bin/env bash
# Root filesystem usage.
set -u
DIR="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)"
. "$DIR/lib.sh"

line="$(df -Pk / 2>/dev/null | tail -n 1)" || { json_empty; exit 0; }
[ -n "${line:-}" ] || { json_empty; exit 0; }

total_k="$(printf '%s\n' "$line" | awk '{print $2}')"
used_k="$(printf '%s\n' "$line"  | awk '{print $3}')"
avail_k="$(printf '%s\n' "$line" | awk '{print $4}')"
pct="$(printf '%s\n' "$line"    | awk '{print $5}' | tr -d '%')"

case "$pct" in ''|*[!0-9]*) json_empty; exit 0 ;; esac

human() {
  local k="$1"
  if command -v numfmt >/dev/null 2>&1; then
    numfmt --to=iec-i --suffix=B $(( k * 1024 ))
  else
    printf '%sK' "$k"
  fi
}

total_h="$(human "$total_k")"
used_h="$(human "$used_k")"
avail_h="$(human "$avail_k")"

cls=""
if [ "$pct" -ge 95 ]; then
  cls="critical"
elif [ "$pct" -ge 85 ]; then
  cls="warning"
fi

tooltip="<b>Root filesystem (/)</b>"
tooltip+=$'\n'"Used:  $used_h / $total_h (${pct}%)"
tooltip+=$'\n'"Free:  $avail_h"
tooltip+=$'\n\nWarning ≥ 85% · Critical ≥ 95%'

icon=$'\uF0A0'
json_out --text "$icon ${pct}%" --tooltip "$tooltip" --class "$cls" --percentage "$pct"
