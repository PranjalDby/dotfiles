#!/usr/bin/env bash
# Bluetooth controls. Left click opens a manager; --toggle flips the adapter.
set -u
DIR="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)"
. "$DIR/lib.sh"

if [ "${1:-}" = "--toggle" ]; then
  if ! command -v bluetoothctl >/dev/null 2>&1; then
    notify "Bluetooth" "bluetoothctl is not installed."
    exit 0
  fi
  powered="$(bluetoothctl show 2>/dev/null | awk -F': ' '/Powered:/ {print $2; exit}')"
  if [ "$powered" = "yes" ]; then
    bluetoothctl power off >/dev/null 2>&1 || true
  else
    bluetoothctl power on >/dev/null 2>&1 || true
  fi
  exit 0
fi

if command -v blueman-manager >/dev/null 2>&1; then
  exec blueman-manager
fi

if command -v bluetoothctl >/dev/null 2>&1; then
  if run_in_terminal bluetoothctl; then
    exit 0
  fi
fi

notify "Bluetooth" "Install blueman or use bluetoothctl."
