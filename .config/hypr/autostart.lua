-- Startup commands. Run once per Hyprland session.

hl.on("hyprland.start", function()
    -- Export the session environment first
    hl.exec_cmd("dbus-update-activation-environment --systemd --all")

    hl.exec_cmd("hypridle")
    -- autocheck where to put waybar
    hl.exec_cmd("sh -c 'while true; do $HOME/.config/waybar/scripts/bar-output.sh; sleep 3; done'")
    -- Start Waybar after the session is ready, logging to a file
    hl.exec_cmd("sh -c 'sleep 2; pgrep -x waybar >/dev/null || ~/.config/waybar/launch.sh > /tmp/waybar.log 2>&1'")

    -- Wallpaper daemon (awww)
    hl.exec_cmd("awww-daemon")

    -- Restore the last Matuwall selection once the awww socket exists
    hl.exec_cmd([[sh -c 'for i in $(seq 1 50); do ls "$XDG_RUNTIME_DIR"/*awww-daemon.sock >/dev/null 2>&1 && break; sleep 0.2; done; awww img "$(cat "$HOME/.local/state/matuwall/last-selection")"']])

    -- Assign default workspace names so Waybar displays them persistently
    for i = 1, 10 do
        local ws_name = "term"
        if i == 1 then ws_name = "1: term" end
        if i == 2 then ws_name = "2: web" end
        if i == 3 then ws_name = "3: code" end
        if i == 4 then ws_name = "4: files" end
        if i == 5 then ws_name = "5: chat" end
        if i == 6 then ws_name = "6: media" end
        if i == 7 then ws_name = "7: vm" end
        if i == 8 then ws_name = "8: docs" end
        if i == 9 then ws_name = "9: chat2" end
        if i == 10 then ws_name = "10: other" end
        hl.exec_cmd("hyprctl dispatch rename-workspace \"" .. i .. "\" \"" .. ws_name .. "\"")
    end

    if not os.getenv("HYPRLAND_NO_SD_TARGET") then
        hl.exec_cmd("systemctl --user start hyprland-session.target")
    end
end)