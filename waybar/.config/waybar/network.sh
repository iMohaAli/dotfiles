s#!/bin/sh
exec 2>>"$HOME/.cache/net-debug.log"; echo "$(date +%T) start" >&2
P="$HOME/.config/waybar/popup.sh"
G=$(printf '\xef\x80\x93')
ssid=$(nmcli -t -f active,ssid dev wifi | grep '^yes' | cut -d: -f2 | head -n1)
sig=$(nmcli -t -f active,signal dev wifi | grep '^yes' | cut -d: -f2 | head -n1)
if [ -n "$ssid" ]; then info="Connected: $ssid  ${sig}%"; else info="Not connected"; fi
if [ "$(nmcli radio wifi)" = enabled ]; then t="Turn Wi-Fi off"; else t="Turn Wi-Fi on"; fi
c=$(printf '%s\n%s\n%s  Detailed settings' "$info" "$t" "$G" | $P network:)
case "$c" in
  "Turn Wi-Fi off") nmcli radio wifi off ;;
  "Turn Wi-Fi on") nmcli radio wifi on ;;
  *Detailed*) kitty nmtui ;;
esac
