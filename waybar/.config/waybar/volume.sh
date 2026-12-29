#!/bin/sh
# Volume popup. Page 1: main output. Pages 2..N+1: one page per app playing sound. Space = next page.
set -f
G=$(printf '\xef\x80\x93')
S=$(mktemp)
T=$(mktemp)
trap 'rm -f "$S" "$T"' EXIT
page=1
sel=0
LOG="$HOME/.cache/vol-debug.log"

add() { printf '%s\t%s\n' "$1" "$2" >> "$T"; }

listing() {
  pactl list sink-inputs | awk '
    function flush() { if (id != "") print id "|" (name != "" ? name : (mname != "" ? mname : "stream")) "|" (mute != "" ? mute : "no") "|" (vol != "" ? vol : "0%") "|" (pid != "" ? pid : "-") "|" (bin != "" ? bin : "-") }
    /^Sink Input #/ { flush(); id=substr($3, 2); name=""; mname=""; mute=""; vol=""; pid=""; bin="" }
    /^[ \t]*Mute:/ { mute=$2 }
    /^[ \t]*Volume:/ && vol == "" { match($0, /[0-9]+%/); vol=substr($0, RSTART, RLENGTH) }
    /application\.name = / { split($0, a, "\""); name=a[2] }
    /application\.process\.id = / { split($0, a, "\""); pid=a[2] }
    /application\.process\.binary = / { split($0, a, "\""); bin=a[2] }
    /media\.name = / { split($0, a, "\""); mname=a[2] }
    END { flush() }
  ' > "$S"
}

findwin() {
  hyprctl clients -j | awk -v pid="$1" -v bin="$2" -v nm="$3" '
    /"address": "0x/ { split($0, a, "\""); n++; ad[n]=a[4] }
    /^    "class":/ { split($0, a, "\""); cl[n]=tolower(a[4]) }
    /^    "pid":/ { s=$2; gsub(/[^0-9]/, "", s); pd[n]=s }
    END {
      for (i=1; i<=n; i++) if (pid != "-" && pd[i] == pid) { print ad[i]; exit }
      b=tolower(bin); m=tolower(nm)
      c[1]=b; x=b; sub(/[-_. ].*/, "", x); c[2]=x
      c[3]=m; y=m; sub(/[-_. ].*/, "", y); c[4]=y
      for (k=1; k<=4; k++) if (length(c[k]) >= 3 && c[k] != "-") for (i=1; i<=n; i++) if (index(cl[i], c[k]) > 0) { print ad[i]; exit }
    }'
}

gofocus() {
  out=$(hyprctl dispatch "hl.dsp.focus({ window = \"address:$1\" })" 2>&1)
  echo "focus $1 -> $out" >> "$LOG"
  case "$out" in
    *ok*) ;;
    *) hyprctl dispatch focuswindow "address:$1" >> "$LOG" 2>&1 ;;
  esac
}

while :; do
  : > "$T"
  listing
  n=$(wc -l < "$S")
  pages=$((n+1))
  if [ "$page" -gt "$pages" ]; then page=1; fi

  if [ "$page" = 1 ]; then
    title="volume"
    v=$(pactl get-sink-volume @DEFAULT_SINK@ | grep -o '[0-9]*%' | head -n1)
    m=$(pactl get-sink-mute @DEFAULT_SINK@ | awk '{print $2}')
    add "Volume: $v   (muted: $m)" true
    add "Increase  +5%" "$HOME/.config/hypr/scripts/volkey.sh up"
    add "Decrease  -5%" "$HOME/.config/hypr/scripts/volkey.sh down"
    add "Mute / Unmute" "$HOME/.config/hypr/scripts/volkey.sh mute"
    add "$G  Detailed settings" "setsid -f pavucontrol"
  else
    line=$(sed -n "$((page-1))p" "$S")
    oldifs=$IFS; IFS='|'; set -- $line; IFS=$oldifs
    id=$1; name=$2; mute=$3; vol=$4; pid=$5; bin=$6
    nn=${vol%\%}; nn=${nn:-0}
    up=$((nn+5)); if [ "$up" -gt 100 ]; then up=100; fi
    dn=$((nn-5)); if [ "$dn" -lt 0 ]; then dn=0; fi
    if [ "$mute" = yes ]; then t=muted; else t=$vol; fi
    title=$(printf '%s' "$name" | cut -c1-10)
    gn=$(printf '%s' "$name" | cut -c1-12)
    add "Volume +5%  ($t)" "pactl set-sink-input-volume $id $up%"
    add "Volume -5%" "pactl set-sink-input-volume $id $dn%"
    if [ "$mute" = yes ]; then ml="Unmute"; else ml="Mute"; fi
    add "$ml" "pactl set-sink-input-mute $id toggle"
    addr=$(findwin "$pid" "$bin" "$name")
    if [ -n "$addr" ]; then add "Go to: $gn" "focus:$addr"; else add "Go to: no window" true; fi
  fi

  if [ "$pages" -gt 1 ]; then
    dots=""; i=1
    while [ "$i" -le "$pages" ]; do
      if [ "$i" = "$page" ]; then dots="$dots●"; else dots="$dots○"; fi
      i=$((i+1))
    done
    prompt="$title $dots:"; hint="space: next"
  else
    prompt="$title:"; hint="Type to filter"
  fi

  idx=$(cut -f1 "$T" | rofi -dmenu -no-custom -format i -selected-row "$sel" -p "$prompt" -theme-str "entry { placeholder: \"$hint\"; }" -kb-custom-1 space -theme-str 'window { location: northeast; anchor: northeast; x-offset: -8px; y-offset: 40px; width: 340px; } listview { lines: 8; fixed-height: false; }')
  rc=$?

  if [ "$rc" = 10 ]; then
    page=$((page % pages + 1))
    sel=0
    continue
  fi
  if [ "$rc" != 0 ]; then exit 0; fi

  cmd=$(sed -n "$((idx+1))p" "$T" | cut -f2)
  case "$cmd" in
    focus:*) gofocus "${cmd#focus:}"; exit 0 ;;
    setsid*) sh -c "$cmd"; exit 0 ;;
  esac
  sh -c "$cmd"
  sleep 0.2
  sel=$idx
done
