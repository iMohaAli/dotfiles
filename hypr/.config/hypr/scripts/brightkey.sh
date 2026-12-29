#!/bin/bash
N=34
now() { brightnessctl -c backlight -m | awk -F, '{gsub("%", "", $4); print $4}'; }
val=$(now)
case "$1" in
  up)   val=$((val + 5)) ;;
  down) val=$((val - 5)) ;;
esac
[ "$val" -gt 100 ] && val=100
[ "$val" -lt 5 ] && val=5
brightnessctl -q -c backlight set "${val}%"
fill=$((val * N / 100))
fc="#7788a4"
hdr="brightness:"
vis=11
pct="${val}%"
pad=$((N - vis - ${#pct}))
[ "$pad" -lt 1 ] && pad=1
sp=$(printf '%*s' "$pad" '')
f=""; e=""; d=""
i=0
while [ $i -lt $N ]; do
  d="${d}╍"
  if [ $i -lt $fill ]; then f="${f}█"; else e="${e}█"; fi
  i=$((i + 1))
done
body="${hdr}${sp}${pct}
<span foreground='#6b6860'>${d}</span>
<span foreground='${fc}'>${f}</span><span foreground='#d9d5cd'>${e}</span>"
notify-send -c osd -t 1500 -h string:x-dunst-stack-tag:brightness "brightness" "$body"
