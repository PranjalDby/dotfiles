#!/bin/bash
cap=$(cat /sys/class/power_supply/BAT*/capacity 2>/dev/null | head -n1)
[ -n "$cap" ] && echo "BAT ${cap}%"
