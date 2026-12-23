#!/bin/bash
# =============================================================================
# autostart.sh — awesome session startup script
#
# Called BY awesome from rc.lua (not by the display manager directly), so it
# has NO window-manager loop — it just starts the background services and
# exits. awesome manages its own wibar and uses native keybindings (no sxhkd).
#
# To autostart your own apps, add:  run "your-app"
# To stop an autostart entry, comment it out with #
# =============================================================================

# run() — start a program only if it is not already running.
# Exact-match (-x) on the 15-char process comm name avoids false "already up"
# hits from loose substring matching.
run() {
  if ! pgrep -x "$(basename "$1" | head -c 15)" >/dev/null; then
    "$@" &
  fi
}

# ── Monitor layout ────────────────────────────────────────────────────────────
# Apply a saved arandr/xrandr screen layout named after the current user.
# Generate your layout with arandr, save it to ~/.screenlayout/<username>.sh
# Uncomment the xrandr line below if you are running inside VirtualBox.
#run xrandr --output Virtual-1 --primary --mode 1920x1080 --pos 0x0 --rotate normal
# screen layout generated with arandr
[ -f "$HOME/.screenlayout/$(whoami).sh" ] && sh "$HOME/.screenlayout/$(whoami).sh"

# ── System tray applets ───────────────────────────────────────────────────────
run nm-applet                                        # NetworkManager wifi/eth tray
run pamac-tray                                       # Arch package manager tray
run variety                                          # Wallpaper rotator
run xfce4-power-manager                              # Battery / display power management
run blueberry-tray                                   # Bluetooth manager tray
run /usr/lib/polkit-gnome/polkit-gnome-authentication-agent-1  # Polkit auth popups (sudo GUI)

# Live ISO only: start the installer (the bootmnt folder exists only in the live session, so this does nothing once
# installed). After the polkit agent, because calamares_polkit asks for the password through pkexec. The pgrep
# guard keeps a reload of this script from opening a second installer.
sh -c '[ -d /run/archiso/bootmnt ] && ! pgrep -x calamares >/dev/null && calamares_polkit -d -style kvantum' &

# ── Compositor ────────────────────────────────────────────────────────────────
# Provides transparency, shadows and smooth window rendering.
# fastcompmgr is the lightweight default; toggle with super+g. One at a time.
run fastcompmgr -c

# ── Keyboard ──────────────────────────────────────────────────────────────────
# awesome uses native keybindings defined in rc.lua — there is no sxhkd here.
run numlockx on                                      # Enable numlock on login

# ── Volume control ────────────────────────────────────────────────────────────
# Started before the default sink exists, pasystray keeps its blue "not connected" logo: wait up to 10 s for it.
# No -S (symbolic icons): awesome's tray announces no icon colours, so GTK draws those black on the dark bar.
(
  i=0
  until pactl list short sinks 2>/dev/null | grep -qF "$(pactl get-default-sink 2>/dev/null)" || [ "$i" -ge 20 ]; do
    sleep 0.5; i=$((i + 1))
  done
  run pasystray
) &

# ── Wallpaper ─────────────────────────────────────────────────────────────────
# Restore the last wallpaper set by feh (saved to ~/.fehbg automatically).
# Falls back to the default Kiro wallpaper if no history exists yet.
if [ -f "$HOME/.fehbg" ]; then
    sh "$HOME/.fehbg" &
else
    feh --bg-fill /usr/share/backgrounds/kiro/kiro-wallpaper.jpg &
fi
