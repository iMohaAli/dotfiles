#!/bin/sh
d="${XDG_RUNTIME_DIR:-/tmp}"
mode=$(cat "$d/numode" 2>/dev/null || echo ws)
if [ "$mode" != icons ]; then exec hyprctl dispatch "hl.dsp.focus({ workspace = $1 })"; fi
w="$HOME/.config/waybar"
case "$1" in
  1) s=power.sh ;;
  2) s=battery.sh ;;
  3) s=volume.sh ;;
  4) s=bluetooth.sh ;;
  5) s=network.sh ;;
  6) s=lang.sh ;;
  *) exit 0 ;;
esac
p="$d/numpop.pid"
if [ -f "$p" ]; then
  kill -s TERM -- "-$(cat "$p")" 2>/dev/null && sleep 0.15
  rm -f "$p"
fi
setsid sh -c 'echo $$ > "$1"; "$2"; rm -f "$1"' _ "$p" "$w/$s" >/dev/null 2>&1 &
