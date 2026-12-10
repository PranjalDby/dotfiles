#!/bin/bash
# Put the bar on the external display when the lid is closed, otherwise on the laptop panel.
# Waybar only restarts when the target output changes.

STATE_FILE="/tmp/waybar-output"

LID=$(cat /proc/acpi/button/lid/*/state 2>/dev/null | awk '{print $2}' | head -n1)
EXT=$(hyprctl monitors -j 2>/dev/null | python3 -c '
import sys, json
for m in json.load(sys.stdin):
    if m["name"] != "eDP-1":
        print(m["name"])
        break
')

if [ "$LID" = "closed" ] && [ -n "$EXT" ]; then
    OUT="$EXT"
else
    OUT="eDP-1"
fi

[ "$OUT" = "$(cat "$STATE_FILE" 2>/dev/null)" ] && exit 0
echo "$OUT" > "$STATE_FILE"

sed "s/\"output\": \"[^\"]*\"/\"output\": \"$OUT\"/" "$HOME/.config/waybar/config.jsonc" > /tmp/waybar-config.jsonc

pkill -x waybar
sleep 0.5
waybar -c /tmp/waybar-config.jsonc -s "$HOME/.config/waybar/style.css" > /tmp/waybar.log 2>&1 &