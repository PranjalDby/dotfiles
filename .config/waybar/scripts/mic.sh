#!/usr/bin/env bash
# Microphone mute/volume state via PulseAudio/PipeWire.
set -u
DIR="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)"
. "$DIR/lib.sh"

if ! command -v pactl >/dev/null 2>&1; then
  json_empty
  exit 0
fi

mute_raw="$(pactl get-source-mute @DEFAULT_SOURCE@ 2>/dev/null)" || { json_empty; exit 0; }
mute="$(printf '%s' "$mute_raw" | awk '{print $2}')"
[ -n "${mute:-}" ] || { json_empty; exit 0; }

volume="$(pactl get-source-volume @DEFAULT_SOURCE@ 2>/dev/null \
  | head -n 1 \
  | grep -oE '[0-9]+%' \
  | head -n 1)" || true
volume="${volume:-0%}"

if [ "$mute" = "yes" ]; then
  icon=$'\uF131'
  text="$icon $volume"
  cls="muted"
  state="Muted"
else
  icon=$'\uF130'
  text="$icon $volume"
  cls=""
  state="Unmuted"
fi

tooltip="Microphone: <b>$state</b>"
tooltip+=$'\n'"Volume: $volume"
tooltip+=$'\n\nLeft click: toggle mute'

json_out --text "$text" --tooltip "$tooltip" --class "$cls"
