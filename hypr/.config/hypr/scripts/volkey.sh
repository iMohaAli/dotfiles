#!/bin/bash
N=34
S=@DEFAULT_AUDIO_SINK@
case "$1" in
  up)   wpctl set-volume -l 1 $S 5%+ ;;
  down) wpctl set-volume $S 5%- ;;
  mute) wpctl set-mute $S toggle ;;
esac
out=$(wpctl get-volume $S)
vol=$(echo "$out" | awk '{printf "%d", $2*100+0.5}')
muted=0
case "$out" in *MUTED*) muted=1 ;; esac
fill=$((vol * N / 100))
[ "$fill" -gt "$N" ] && fill=$N
fc="#7788a4"
hdr="volume:"
vis=7
if [ "$muted" = 1 ]; then
  fc="#a63d3d"
  hdr="volume: <i>(muted)</i>"
  vis=15
fi
pct="${vol}%"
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
notify-send -c osd -t 1500 -h string:x-dunst-stack-tag:volume "volume" "$body"
