#!/usr/bin/env bash
# Power menu. Prefers the configured wlogout, with a wofi fallback.
set -u
DIR="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)"
. "$DIR/lib.sh"

if command -v wlogout >/dev/null 2>&1; then
  exec wlogout --protocol layer-shell
fi

run_action() {
  case "$1" in
    Lock)     command -v hyprlock >/dev/null 2>&1 && exec hyprlock; exec loginctl lock-session ;;
    Logout)   command -v hyprctl >/dev/null 2>&1 && exec hyprctl dispatch exit; exec loginctl terminate-user "$USER" ;;
    Suspend)  exec systemctl suspend ;;
    Reboot)   exec systemctl reboot ;;
    Shutdown) exec systemctl poweroff ;;
  esac
}

if command -v wofi >/dev/null 2>&1; then
  choice="$(printf '%s\n' "Lock" "Logout" "Suspend" "Reboot" "Shutdown" \
    | wofi --dmenu --prompt "Power" --width 260 --height 280 --cache-file /dev/null)" || exit 0
  [ -n "$choice" ] || exit 0
  run_action "$choice"
fi

notify "Power menu" "Install wlogout or wofi to use the power menu."
