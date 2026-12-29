#!/bin/bash
# Screenshot helper: shot.sh full|region|window
dir="$HOME/Pictures/Screenshots"
mkdir -p "$dir"
f="$dir/shot-$(date +%Y-%m-%d_%H-%M-%S).png"
case "$1" in
  full)
    out=$(hyprctl monitors -j | jq -r '.[] | select(.focused) | .name')
    grim -o "$out" "$f" ;;
  region)
    geom=$(slurp -b '#e4e0d8aa' -c '#7788a4ff' -s '#7788a433' -w 2)
    if [ -z "$geom" ]; then exit 0; fi
    grim -g "$geom" "$f" ;;
  window)
    geom=$(hyprctl activewindow -j | jq -r 'if .address then "\(.at[0]),\(.at[1]) \(.size[0])x\(.size[1])" else empty end')
    if [ -z "$geom" ]; then notify-send "screenshot" "no active window"; exit 0; fi
    grim -g "$geom" "$f" ;;
  *) echo "usage: shot.sh full|region|window"; exit 1 ;;
esac
if [ -s "$f" ]; then
  wl-copy --type image/png < "$f"
  notify-send "screenshot" "saved: $(basename "$f")   (copied)"
fi
