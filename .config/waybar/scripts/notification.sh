#!/usr/bin/env bash
# Notification daemon indicator (dunst first, then swaync/mako).
set -u
DIR="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)"
. "$DIR/lib.sh"

if [ "${1:-}" = "--show" ]; then
  if command -v dunstctl >/dev/null 2>&1; then
    dunstctl history-pop >/dev/null 2>&1 || true
  elif command -v swaync-client >/dev/null 2>&1; then
    swaync-client -t -sw >/dev/null 2>&1 || true
  elif command -v makoctl >/dev/null 2>&1; then
    makoctl restore >/dev/null 2>&1 || true
  fi
  exit 0
fi

if [ "${1:-}" = "--close-all" ]; then
  if command -v dunstctl >/dev/null 2>&1; then
    dunstctl close-all >/dev/null 2>&1 || true
  elif command -v swaync-client >/dev/null 2>&1; then
    swaync-client -C >/dev/null 2>&1 || true
  elif command -v makoctl >/dev/null 2>&1; then
    makoctl dismiss --all >/dev/null 2>&1 || true
  fi
  exit 0
fi

if command -v dunstctl >/dev/null 2>&1; then
  waiting="$(dunstctl count waiting 2>/dev/null)" || { json_empty; exit 0; }
  displayed="$(dunstctl count displayed 2>/dev/null)" || displayed=0
  paused="$(dunstctl is-paused 2>/dev/null)" || paused=false
  case "$waiting" in ''|*[!0-9]*) waiting=0 ;; esac
  case "$displayed" in ''|*[!0-9]*) displayed=0 ;; esac
  count=$(( waiting + displayed ))

  if [ "$paused" = "true" ]; then
    icon=$'\uF1F6'; cls="dnd"
  elif [ "$count" -gt 0 ]; then
    icon=$'\uF0F3'; cls="has-notifications"
  else
    icon=$'\uF0F3'; cls="idle"
  fi

  text="$icon "
  [ "$count" -gt 0 ] && text+="$count"

  tooltip="<b>Notifications</b>"
  tooltip+=$'\n'"$count pending"
  [ "$paused" = "true" ] && tooltip+=$'\n'"Do Not Disturb is on"
  tooltip+=$'\n\nLeft click: show latest'
  tooltip+=$'\nRight click: close all'

  json_out --text "$text" --tooltip "$tooltip" --class "$cls"
  exit 0
fi

# swaync fallback.
if command -v swaync-client >/dev/null 2>&1; then
  count="$(swaync-client -c 2>/dev/null)" || { json_empty; exit 0; }
  case "$count" in ''|*[!0-9]*) json_empty; exit 0 ;; esac
  text=$'\uF0F3'
  cls="idle"
  if [ "$count" -gt 0 ]; then
    text+=" $count"
    cls="has-notifications"
  fi
  json_out --text "$text" --tooltip "Notifications: $count pending" --class "$cls"
  exit 0
fi

# mako fallback.
if command -v makoctl >/dev/null 2>&1; then
  raw="$(makoctl list -j 2>/dev/null)" || { json_empty; exit 0; }
  count="$(printf '%s' "$raw" | jq 'length' 2>/dev/null)" || count=0
  case "$count" in ''|*[!0-9]*) count=0 ;; esac
  text=$'\uF0F3'
  cls="idle"
  if [ "$count" -gt 0 ]; then
    text+=" $count"
    cls="has-notifications"
  fi
  json_out --text "$text" --tooltip "Notifications: $count pending" --class "$cls"
  exit 0
fi

json_empty
