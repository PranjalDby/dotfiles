#!/bin/bash
cap=$(cat /sys/class/power_supply/BAT0/capacity 2>/dev/null)
[ -z "$cap" ] && exit 0
status=$(cat /sys/class/power_supply/BAT0/status 2>/dev/null)
if [ "$status" = "Charging" ]; then icon=$'\uf0e7'
elif [ "$cap" -ge 90 ]; then icon=$'\uf240'
elif [ "$cap" -ge 60 ]; then icon=$'\uf241'
elif [ "$cap" -ge 30 ]; then icon=$'\uf242'
elif [ "$cap" -ge 10 ]; then icon=$'\uf243'
else icon=$'\uf244'
fi
echo "$icon ${cap}%"
