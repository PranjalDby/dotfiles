#!/usr/bin/env bash
# Currently playing media via playerctl.
set -u
DIR="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)"
. "$DIR/lib.sh"

if ! command -v playerctl >/dev/null 2>&1; then
  json_empty
  exit 0
fi

status="$(playerctl status 2>/dev/null)" || true
[ -n "${status:-}" ] || { json_empty; exit 0; }

title="$(playerctl metadata title 2>/dev/null)" || true
artist="$(playerctl metadata artist 2>/dev/null)" || true
album="$(playerctl metadata album 2>/dev/null)" || true
player="$(playerctl metadata --format '{{playerName}}' 2>/dev/null)" || true

case "$status" in
  Playing) icon=$'\uF04B'; cls="playing" ;;
  Paused)  icon=$'\uF04C'; cls="paused" ;;
  *)       icon=$'\uF04C'; cls="stopped" ;;
esac

if [ -n "${artist:-}" ] && [ -n "${title:-}" ]; then
  display="${title} — ${artist}"
elif [ -n "${title:-}" ]; then
  display="$title"
elif [ -n "${player:-}" ]; then
  display="$player"
else
  display="Media"
fi

# Escape for Pango markup (Waybar label uses markup)
display="$(html_escape "$display")"

# Keep the bar tidy while still leaving enough text to identify the track.
max=48
if [ "${#display}" -gt "$max" ]; then
  display="${display:0:$((max - 1))}…"
fi

tooltip="<b>$(html_escape "${title:-Unknown title}")</b>"
[ -n "${artist:-}" ] && tooltip+=$'\n'"$(html_escape "$artist")"
[ -n "${album:-}" ] && tooltip+=$'\n'"<i>$(html_escape "$album")</i>"
[ -n "${player:-}" ] && tooltip+=$'\n'"$player · $status"
tooltip+=$'\n\nLeft click: play/pause'
tooltip+=$'\nScroll: previous / next'

json_out --text "$icon $display" --tooltip "$tooltip" --class "$cls"
