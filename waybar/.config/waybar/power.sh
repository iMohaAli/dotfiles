#!/bin/sh
c=$(printf 'Shutdown\nReboot\nLogout\nCancel' | "$HOME/.config/waybar/popup.sh" power:)
case "$c" in
  Shutdown) systemctl poweroff ;;
  Reboot) systemctl reboot ;;
  Logout) hyprctl dispatch "hl.dsp.exit()" ;;
esac
