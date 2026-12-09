#!/bin/sh
# Wait for Wayland and Hyprland IPC sockets, then start waybar.

for i in $(seq 1 40); do
    WAYLAND_DISPLAY=$(ls "$XDG_RUNTIME_DIR" 2>/dev/null | grep -m1 -E '^wayland-[0-9]+$')
    [ -n "$WAYLAND_DISPLAY" ] && break
    sleep 0.25
done

# Use the signature from the environment if set, otherwise find the newest instance
if [ -z "$HYPRLAND_INSTANCE_SIGNATURE" ]; then
    HYPRLAND_INSTANCE_SIGNATURE=$(ls -t "$XDG_RUNTIME_DIR/hypr" 2>/dev/null | head -n1)
fi

# Wait for Hyprland's IPC socket, which the workspaces module needs
for i in $(seq 1 40); do
    [ -S "$XDG_RUNTIME_DIR/hypr/$HYPRLAND_INSTANCE_SIGNATURE/.socket.sock" ] && break
    sleep 0.25
done

export WAYLAND_DISPLAY HYPRLAND_INSTANCE_SIGNATURE
(sleep 3 && pkill -SIGUSR2 waybar) &
export WAYLAND_DISPLAY HYPRLAND_INSTANCE_SIGNATURE
exec waybar -c "$HOME/.config/waybar/config.jsonc" -s "$HOME/.config/waybar/style.css"