#!/bin/bash
# Wi-Fi menu: pick a visible network or a hidden one, enter a password if needed, connect.

notify() { notify-send -a "Wi-Fi" "$1" "$2" 2>/dev/null; }

# Text input through rofi. A blank line is fed in so the prompt appears.
ask() {
    if [ "$2" = "pw" ]; then
        echo "" | rofi -dmenu -password -l 0 -p "$1"
    else
        echo "" | rofi -dmenu -l 0 -p "$1"
    fi
}

connect() { # connect SSID SECURITY
    local ssid=$1 sec=$2 pass
    if nmcli -t -f NAME connection show | grep -Fxq "$ssid"; then
        if nmcli connection up id "$ssid" >/dev/null 2>&1; then
            notify "Connected" "$ssid"
        else
            notify "Failed" "Could not connect to $ssid"
        fi
        return
    fi

    if [ -n "$sec" ] && [ "$sec" != "--" ]; then
        pass=$(ask "Password for $ssid" pw)
        [ -z "$pass" ] && return
        nmcli device wifi connect "$ssid" password "$pass" >/dev/null 2>&1
    else
        nmcli device wifi connect "$ssid" >/dev/null 2>&1
    fi

    if [ $? -eq 0 ]; then
        notify "Connected" "$ssid"
    else
        nmcli connection delete id "$ssid" >/dev/null 2>&1
        notify "Failed" "Could not connect to $ssid"
    fi
}

if [ "$(nmcli radio wifi)" = "disabled" ]; then
    nmcli radio wifi on
fi

nmcli device wifi rescan >/dev/null 2>&1

# Fields: IN-USE, SIGNAL, SECURITY, SSID (SSID last so colons inside it are kept)
mapfile -t raw < <(nmcli -t -f IN-USE,SIGNAL,SECURITY,SSID device wifi list 2>/dev/null)

declare -a ssids secs labels
declare -A seen

for line in "${raw[@]}"; do
    inuse=${line%%:*};    rest=${line#*:}
    signal=${rest%%:*};   rest=${rest#*:}
    security=${rest%%:*}; ssid=${rest#*:}
    ssid=${ssid//\\:/:}
    [ -z "$ssid" ] && continue
    [ -n "${seen[$ssid]}" ] && continue
    seen[$ssid]=1

    mark=" ";  [ "$inuse" = "*" ] && mark="●"
    lock=" ";  [ -n "$security" ] && [ "$security" != "--" ] && lock="🔒"

    ssids+=("$ssid")
    secs+=("$security")
    labels+=("$mark  $(printf '%3s' "$signal")%  $lock  $ssid")
done

n=${#ssids[@]}
labels+=("+  Connect to hidden network")
labels+=("⏻  Toggle Wi-Fi")

choice=$(printf '%s\n' "${labels[@]}" | rofi -dmenu -i -format i -p "Wi-Fi")
[ -z "$choice" ] && exit 0

if [ "$choice" -eq "$n" ]; then
    ssid=$(ask "Network name (SSID)")
    [ -z "$ssid" ] && exit 0
    pass=$(ask "Password (blank if open)" pw)
    if [ -n "$pass" ]; then
        nmcli device wifi connect "$ssid" password "$pass" hidden yes >/dev/null 2>&1
    else
        nmcli device wifi connect "$ssid" hidden yes >/dev/null 2>&1
    fi
    [ $? -eq 0 ] && notify "Connected" "$ssid" || notify "Failed" "Could not connect to $ssid"
    exit 0
fi

if [ "$choice" -eq "$((n + 1))" ]; then
    if [ "$(nmcli radio wifi)" = "enabled" ]; then
        nmcli radio wifi off && notify "Wi-Fi" "Turned off"
    else
        nmcli radio wifi on && notify "Wi-Fi" "Turned on"
    fi
    exit 0
fi

connect "${ssids[$choice]}" "${secs[$choice]}"