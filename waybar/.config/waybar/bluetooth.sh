#!/bin/sh
# Bluetooth popup. Page 1: menu. Page 2: Bluetooth audio (receiving / sending). Space switches pages.
G=$(printf '\xef\x80\x93')
T=$(mktemp)
trap 'rm -f "$T"' EXIT
page=1
sel=0

add() { printf '%s\t%s\n' "$1" "$2" >> "$T"; }

rows() {
  # args: label volume-text up-command down-command mute-command
  add "$1" true
  add "$2" "$3"
  add "$4" "$5"
  add "$6" "$7"
}

audio() {
  k=$1; d=$2; l=$3
  v=$(pactl get-$k-volume "$d" | grep -o '[0-9]*%' | head -n1)
  m=$(pactl get-$k-mute "$d" | awk '{print $2}')
  s=$(pactl list short ${k}s | awk -v n="$d" '$2 == n {print $NF}')
  nn=${v%\%}; nn=${nn:-0}
  up=$((nn+5)); if [ "$up" -gt 100 ]; then up=100; fi
  dn=$((nn-5)); if [ "$dn" -lt 0 ]; then dn=0; fi
  if [ "$m" = yes ]; then t=muted; else t=$v; fi
  if [ "$s" != RUNNING ]; then t="$t idle"; fi
  add "$l: $t" true
  add "$l +5%" "pactl set-$k-volume '$d' $up%"
  add "$l -5%" "pactl set-$k-volume '$d' $dn%"
  add "$l mute" "pactl set-$k-mute '$d' toggle"
}

stream() {
  id=$1; l=$2
  set -- $(pactl list sink-inputs | awk -v id="$id" '/^Sink Input #/ {on = ($3 == "#" id)} on && /Mute:/ {m=$2} on && /Corked:/ {c=$2} on && /Volume:/ && v == "" {match($0, /[0-9]+%/); v=substr($0, RSTART, RLENGTH)} END {print m, v, c}')
  m=$1; v=$2; c=$3
  nn=${v%\%}; nn=${nn:-0}
  up=$((nn+5)); if [ "$up" -gt 100 ]; then up=100; fi
  dn=$((nn-5)); if [ "$dn" -lt 0 ]; then dn=0; fi
  if [ "$m" = yes ]; then t=muted; else t=$v; fi
  if [ "$c" = yes ]; then t="$t idle"; fi
  add "$l: $t" true
  add "$l +5%" "pactl set-sink-input-volume $id $up%"
  add "$l -5%" "pactl set-sink-input-volume $id $dn%"
  add "$l mute" "pactl set-sink-input-mute $id toggle"
}

while :; do
  : > "$T"
  powered=$(bluetoothctl show | awk '/Powered:/ {print $2}')
  sink=$(pactl list short sinks | awk '$2 ~ /^bluez.output/ {print $2; exit}')
  src=$(pactl list short sources | awk '$2 ~ /^bluez.input/ {print $2; exit}')
  rin=$(pactl list sink-inputs | awk '/^Sink Input #/ {id=substr($3, 2)} /node.name = "bluez.input/ {print id; exit}')
  if [ -z "$sink$rin" ]; then page=1; fi

  if [ "$page" = 1 ]; then
    prompt="bluetooth:"
    cname=$(bluetoothctl devices Connected | head -n1 | cut -d' ' -f3-)
    if [ "$powered" != yes ]; then
      add "Bluetooth is off" true
      add "Turn Bluetooth on" "bluetoothctl power on"
    else
      if [ -n "$cname" ]; then add "Connected: $cname" true; else add "No device connected" true; fi
      add "Turn Bluetooth off" "bluetoothctl power off"
      bluetoothctl devices Paired | while read -r w m n; do
        if bluetoothctl info "$m" | grep -q 'Connected: yes'; then
          add "Disconnect: $n" "bluetoothctl disconnect $m"
        else
          add "Connect: $n" "bluetoothctl connect $m"
        fi
      done
    fi
    add "$G  Detailed settings" "setsid -f blueman-manager"
  else
    prompt="audio:"
    if [ -n "$rin" ]; then
      stream "$rin" Receiving
    fi
    if [ -n "$sink" ]; then audio sink "$sink" Sending; fi
  fi

  hint="Type to filter"
  if [ -n "$sink$rin" ]; then
    if [ "$page" = 1 ]; then prompt="bluetooth ●○:"; hint="space: audio"; else prompt="audio ○●:"; hint="space: bluetooth"; fi
  fi

  idx=$(cut -f1 "$T" | rofi -dmenu -no-custom -format i -selected-row "$sel" -p "$prompt" -theme-str "entry { placeholder: \"$hint\"; }" -kb-custom-1 space -theme-str 'window { location: northeast; anchor: northeast; x-offset: -8px; y-offset: 40px; width: 340px; } listview { lines: 8; fixed-height: false; }')
  rc=$?

  if [ "$rc" = 10 ]; then
    if [ -n "$sink$rin" ]; then if [ "$page" = 1 ]; then page=2; else page=1; fi; fi
    sel=0
    continue
  fi
  if [ "$rc" != 0 ]; then break; fi

  cmd=$(sed -n "$((idx+1))p" "$T" | cut -f2)
  sh -c "$cmd"
  sleep 0.2
  if [ "$page" = 2 ]; then sel=$idx; continue; fi
  break
done
