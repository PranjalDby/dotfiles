#!/usr/bin/env bash
# power-profiles-daemon state. Run with --cycle to advance the profile.
set -u
DIR="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)"
. "$DIR/lib.sh"

if ! command -v powerprofilesctl >/dev/null 2>&1; then
  json_empty
  exit 0
fi

if [ "${1:-}" = "--cycle" ]; then
  current="$(powerprofilesctl get 2>/dev/null)" || true
  case "$current" in
    performance) next="balanced" ;;
    balanced)    next="power-saver" ;;
    power-saver) next="performance" ;;
    *)           next="balanced" ;;
  esac
  powerprofilesctl set "$next" >/dev/null 2>&1 || true
  exit 0
fi

profile="$(powerprofilesctl get 2>/dev/null)" || { json_empty; exit 0; }
[ -n "${profile:-}" ] || { json_empty; exit 0; }

case "$profile" in
  performance)
    icon=$'\uF135'; name="Performance"
    desc="Maximum performance, higher power draw." ;;
  power-saver)
    icon=$'\uF06C'; name="Power Saver"
    desc="Lower power draw and longer battery life." ;;
  balanced)
    icon=$'\uF24E'; name="Balanced"
    desc="Balance between performance and power use." ;;
  *)
    icon=$'\uF24E'; name="$profile"
    desc="Power profile reported by power-profiles-daemon." ;;
esac

tooltip="Power profile: <b>$name</b>"
tooltip+=$'\n'"$desc"
tooltip+=$'\n\nLeft click: cycle profile'

json_out --text "$icon $name" --tooltip "$tooltip" --class "$profile"
