#!/usr/bin/env bash
# Notification manager: styles, history, do-not-disturb, clear all
DIR="$HOME/.config/dunst"
CONF="$DIR/dunstrc.d/60-notif.conf"
STATE="$DIR/style"
GREY="#6b6860"; ACC="#7788a4"; RED="#a63d3d"; ALT="#d9d5cd"; LIGHT="#f4f2ee"
DASH=$(printf '╍%.0s' $(seq 1 34))
styles=(A D E F G)

# one-time backup of the approved design
if [ ! -f "$CONF.bak-style" ]; then cp "$CONF" "$CONF.bak-style"; fi

# menu PROMPT PLACEHOLDER SELECTED WIDTH [extra rofi args]  (same look as Super+P)
menu() {
  rofi -dmenu -i -p "$1" -format i -selected-row "$3" "${@:5}" -theme-str "entry { placeholder: \"$2\"; } window { location: northeast; anchor: northeast; x-offset: -8px; y-offset: 40px; width: ${4}px; } listview { lines: 8; fixed-height: false; }"
}

desc() {
  case "$1" in
    A) echo "title + dashed line" ;;
    D) echo "accent frame" ;;
    E) echo "title as selected row" ;;
    F) echo "prompt style" ;;
    G) echo "alternate-row title" ;;
  esac
}

# print the dunst config of one style
gen() {
  local fw=0 fmt crit
  case "$1" in
    A|D)
      fmt="<b>%s</b>\n<span foreground='$GREY'>$DASH</span>\n%b"
      crit="<span foreground='$RED'><b>%s</b> <i>(critical)</i></span>\n<span foreground='$RED'>$DASH</span>\n%b"
      if [ "$1" = D ]; then fw=3; fi ;;
    E)
      fmt="<span background='$ACC' foreground='$LIGHT'><b> %s </b></span>\n%b"
      crit="<span background='$RED' foreground='$LIGHT'><b> %s </b></span> <i>(critical)</i>\n%b" ;;
    F)
      fmt="<span foreground='$GREY'>%s </span><b><span foreground='$ACC'>›</span></b>\n%b"
      crit="<span foreground='$RED'><b>%s ›</b></span> <i>(critical)</i>\n%b" ;;
    G)
      fmt="<span background='$ALT'><b> %s </b></span>\n%b"
      crit="<span background='$RED' foreground='$LIGHT'><b> %s </b></span> <i>(critical)</i>\n%b" ;;
  esac
  cat <<EOF
[global]
markup = full
icon_position = off
gap_size = 6
frame_width = $fw
frame_color
mkdir -p ~/.config/hypr/scripts; (set -C; cat > ~/.config/hypr/scripts/notif.sh <<'ENDOFSCRIPT'
#!/usr/bin/env bash
# Notification manager: styles, history, do-not-disturb, clear all
DIR="$HOME/.config/dunst"
CONF="$DIR/dunstrc.d/60-notif.conf"
STATE="$DIR/style"
GREY="#6b6860"; ACC="#7788a4"; RED="#a63d3d"; ALT="#d9d5cd"; LIGHT="#f4f2ee"
DASH=$(printf '╍%.0s' $(seq 1 34))
styles=(A D E F G)

# one-time backup of the approved design
if [ ! -f "$CONF.bak-style" ]; then cp "$CONF" "$CONF.bak-style"; fi

# menu PROMPT PLACEHOLDER SELECTED WIDTH [extra rofi args]  (same look as Super+P)
menu() {
  rofi -dmenu -i -p "$1" -format i -selected-row "$3" "${@:5}" -theme-str "entry { placeholder: \"$2\"; } window { location: northeast; anchor: northeast; x-offset: -8px; y-offset: 40px; width: ${4}px; } listview { lines: 8; fixed-height: false; }"
}

desc() {
  case "$1" in
    A) echo "title + dashed line" ;;
    D) echo "accent frame" ;;
    E) echo "title as selected row" ;;
    F) echo "prompt style" ;;
    G) echo "alternate-row title" ;;
  esac
}

# print the dunst config of one style
gen() {
  local fw=0 fmt crit
  case "$1" in
    A|D)
      fmt="<b>%s</b>\n<span foreground='$GREY'>$DASH</span>\n%b"
      crit="<span foreground='$RED'><b>%s</b> <i>(critical)</i></span>\n<span foreground='$RED'>$DASH</span>\n%b"
      if [ "$1" = D ]; then fw=3; fi ;;
    E)
      fmt="<span background='$ACC' foreground='$LIGHT'><b> %s </b></span>\n%b"
      crit="<span background='$RED' foreground='$LIGHT'><b> %s </b></span> <i>(critical)</i>\n%b" ;;
    F)
      fmt="<span foreground='$GREY'>%s </span><b><span foreground='$ACC'>›</span></b>\n%b"
      crit="<span foreground='$RED'><b>%s ›</b></span> <i>(critical)</i>\n%b" ;;
    G)
      fmt="<span background='$ALT'><b> %s </b></span>\n%b"
      crit="<span background='$RED' foreground='$LIGHT'><b> %s </b></span> <i>(critical)</i>\n%b" ;;
  esac
  cat <<EOF
[global]
markup = full
icon_position = off
gap_size = 6
frame_width = $fw
frame_color = "$ACC"
format = "$fmt"

[critical]
msg_urgency = critical
format = "$crit"
EOF
}

apply() {
  gen "$1" > "$CONF"
  echo "$1" > "$STATE"
  dunstctl reload
  sleep 0.5
  notify-send "style $1" "iMohaAli: send me the file"
  notify-send -u critical "battery" "Battery at 8%, plug in the charger"
}

show_history() {
  local list
  list=$(dunstctl history | jq -r '.data[0][:15][] | "\(.appname.data)  \(.summary.data)  \(.body.data | gsub("\n";" "))" | .[0:52]')
  if [ -z "$list" ]; then list="(empty)"; fi
  printf '%s\n' "$list" | menu "history ○●:" "newest first" 0 520 > /dev/null
}

show_history() {
  local list
  list=$(dunstctl history | jq -r '.data[0][:15][] | "\(.appname.data)  \(.summary.data)  \(.body.data | gsub("\n";" "))" | .[0:52]')
  if [ -z "$list" ]; then list="(empty)"; fi
  printf '%s\n' "‹ back" "$list" | menu "history ○●:" "esc: back" 0 520 > /dev/null
}

while true; do
  cur=$(cat "$STATE" 2>/dev/null)
  if [ -z "$cur" ]; then cur=A; fi
  if [ "$(dunstctl is-paused)" = true ]; then dnd=on; else dnd=off; fi

  items=()
  row=0; i=0
  for s in "${styles[@]}"; do
    if [ "$s" = "$cur" ]; then mark="●"; row=$i; else mark="○"; fi
    items+=("$mark style $s   $(desc "$s")")
    i=$((i+1))
  done
  items+=("History" "Do not disturb: $dnd" "Clear all")

  sel=$(printf '%s\n' "${items[@]}" | menu "notify ●:" "now: style $cur   dnd: $dnd" "$row" 440)
  if [ -z "$sel" ]; then exit 0; fi

  case "$sel" in
    0|1|2|3|4) apply "${styles[$sel]}"; exit 0 ;;
    5) show_history ;;
    6)
      if [ "$dnd" = on ]; then
        dunstctl set-paused false
        notify-send "do not disturb" "off"
      else
        notify-send "do not disturb" "on"
        sleep 2
        dunstctl set-paused true
      fi
      exit 0 ;;
    7) dunstctl close-all; dunstctl history-clear; exit 0 ;;
  esac
done
