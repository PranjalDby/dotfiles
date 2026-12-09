#!/usr/bin/env bash
# Shared helpers for the Waybar custom modules in this directory.
# Sourced, never executed directly.

# Escape a string so it can be embedded in a JSON string literal.
json_escape() {
  local s="${1-}"
  s="${s//\\/\\\\}"
  s="${s//\"/\\\"}"
  s="${s//$'\n'/\\n}"
  s="${s//$'\r'/\\r}"
  s="${s//$'\t'/\\t}"
  printf '%s' "$s"
}

# Escape dynamic text for Pango markup used inside Waybar tooltips.
html_escape() {
  local s="${1-}"
  s="${s//&/&amp;}"
  s="${s//</&lt;}"
  s="${s//>/&gt;}"
  printf '%s' "$s"
}

# Emit the JSON object Waybar expects from a custom module.
# Usage: json_out --text TEXT --tooltip TEXT --class CLASS --percentage N
json_out() {
  local text="" tooltip="" class="" percentage=""
  while [ "$#" -gt 0 ]; do
    case "$1" in
      --text)       text="${2-}";       shift 2 ;;
      --tooltip)    tooltip="${2-}";    shift 2 ;;
      --class)      class="${2-}";      shift 2 ;;
      --percentage) percentage="${2-}"; shift 2 ;;
      *) shift ;;
    esac
  done

  if command -v jq >/dev/null 2>&1; then
    jq -cn \
      --arg text "$text" \
      --arg tooltip "$tooltip" \
      --arg class "$class" \
      --arg percentage "$percentage" \
      '{text: $text, tooltip: $tooltip, class: $class}
       + (if $percentage == "" then {} else {percentage: (($percentage | tonumber?) // 0)} end)'
  else
    printf '{"text":"%s","tooltip":"%s","class":"%s"}\n' \
      "$(json_escape "$text")" "$(json_escape "$tooltip")" "$(json_escape "$class")"
  fi
}

# Emit a hidden/empty module payload.
json_empty() {
  printf '{"text":""}\n'
}

# Send a desktop notification if a notification client exists.
notify() {
  command -v notify-send >/dev/null 2>&1 && \
    notify-send -a "Waybar" "${1:-Waybar}" "${2:-}"
}

# Find an installed terminal emulator (prints the command name).
find_terminal() {
  local t
  for t in kitty alacritty foot wezterm konsole gnome-terminal xfce4-terminal xterm; do
    if command -v "$t" >/dev/null 2>&1; then
      printf '%s' "$t"
      return 0
    fi
  done
  return 1
}

# Replace the current process with a terminal running the supplied command.
# Usage: run_in_terminal bash -lc 'sudo pacman -Syu'
run_in_terminal() {
  local term
  term="$(find_terminal)" || return 1
  case "$term" in
    gnome-terminal) exec "$term" -- "$@" ;;
    *)              exec "$term" -e "$@" ;;
  esac
}
