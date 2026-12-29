#!/bin/bash
# Win+P style display menu (page 1) and external screen settings (page 2).
INT="eDP-1"
W1=340
W2=470

# state: one line per monitor -> name|disabled|WxH|refresh|x|y|scale|mirrorOf|modes
state() {
  hyprctl monitors all | awk '
  function emit() { print n "|" dis "|" res "|" ref "|" x "|" y "|" sc "|" mir "|" modes }
  /^Monitor / { if (n != "") emit(); n = $2; dis = "false"; mir = "none"; modes = ""; res = ""; ref = "0"; x = 0; y = 0; sc = "1"; next }
  /^[ \t]+[0-9]+x[0-9]+@[0-9.]+ at / { split($1, a, "@"); res = a[1]; ref = a[2]; split($3, p, "x"); x = p[1]; y = p[2]; next }
  /^[ \t]+scale:/ { sc = $2; next }
  /^[ \t]+disabled:/ { dis = $2; next }
  /^[ \t]+mirrorOf:/ { mir = $2; next }
  /^[ \t]+availableModes:/ { sub(/^[ \t]+availableModes:[ \t]*/, ""); modes = $0; next }
  END { if (n != "") emit() }'
}

load() {
  ext=""; extdis="true"; res=""; ref="0"; ex=0; ey=0; sc="1"; mir="none"; modes=""
  ires=""; idis="false"
  while IFS='|' read -r n d r f x y s m md; do
    if [ "$n" = "$INT" ]; then ires="$r"; idis="$d"; continue; fi
    if [ -z "$ext" ]; then
      ext="$n"; extdis="$d"; res="$r"; ref="$f"; ex="$x"; ey="$y"; sc="$s"; mir="$m"; modes="$md"
    fi
  done < <(state)
  active=0
  if [ -n "$ext" ] && [ "$extdis" != "true" ]; then active=1; fi
  cur=2
  if [ "$active" = 0 ]; then cur=0
  elif [ "$idis" = "true" ]; then cur=3
  elif [ "$mir" != "none" ] && [ -n "$mir" ]; then cur=1
  fi
}

# menu PROMPT PLACEHOLDER SELECTED WIDTH [extra rofi args]
menu() {
  rofi -dmenu -i -p "$1" -format i -selected-row "$3" "${@:5}" -theme-str "entry { placeholder: \"$2\"; } window { location: northeast; anchor: northeast; x-offset: -8px; y-offset: 40px; width: ${4}px; } listview { lines: 8; fixed-height: false; }"
}

# apply MODE POSITION SCALE  (empty = keep current); keeps mirroring if active
apply_ext() {
  local m="${1:-${res}@${ref}}" p="$2" s="${3:-$sc}" mirror=""
  if [ "$mir" != "none" ] && [ -n "$mir" ]; then
    mirror=", mirror = \"$INT\""
    if [ -z "$p" ]; then p="auto"; fi
  fi
  if [ -z "$p" ]; then p="${ex}x${ey}"; fi
  hyprctl eval "hl.monitor({ output = \"$ext\", mode = \"$m\", position = \"$p\", scale = $s$mirror })"
  sleep 0.5
}

resolutions() { printf '%s\n' $modes | sed 's/@.*//' | awk '!s[$0]++' | sort -t x -k1,1nr -k2,2nr; }
best_ref() { printf '%s\n' $modes | grep "^$1@" | head -1 | sed 's/.*@//; s/Hz//'; }

settings_page() {
  load
  local pos="right of laptop"
  if [ "$cur" = 1 ]; then pos="mirrored"
  elif [ "$ex" -lt 0 ]; then pos="left of laptop"
  elif [ "$ey" -lt 0 ]; then pos="above laptop"
  elif [ "$ey" -gt 0 ]; then pos="below laptop"
  fi
  local rows
  rows=$(printf '%s\n' \
    "Resolution   ($res)" \
    "Refresh rate   ($(printf '%.0f' "$ref") Hz)" \
    "Scale   ($sc)" \
    "Position   ($pos)" \
    "Best fit for laptop   (fix stretched image)" \
    "Reset to auto")
  local choice rc
  choice=$(printf '%s\n' "$rows" | menu "screen ○●:" "$ext   space: project" 0 $W2 -kb-custom-1 space)
  rc=$?
  if [ "$rc" = 10 ]; then return 10; fi
  if [ -z "$choice" ]; then return 1; fi
  case "$choice" in
    0) local r
       r=$(resolutions | menu "resolution:" "now: $res" 0 $W2)
       if [ -n "$r" ]; then
         local pick; pick=$(resolutions | sed -n "$((r + 1))p")
         apply_ext "${pick}@$(best_ref "$pick")"
       fi ;;
    1) local r
       r=$(printf '%s\n' $modes | grep "^$res@" | sed 's/.*@//; s/Hz//' | menu "refresh:" "now: $(printf '%.0f' "$ref") Hz" 0 $W2)
       if [ -n "$r" ]; then
         local pick; pick=$(printf '%s\n' $modes | grep "^$res@" | sed 's/.*@//; s/Hz//' | sed -n "$((r + 1))p")
         apply_ext "${res}@${pick}"
       fi ;;
2) local r
       r=$(printf '%s\n' 1 1.25 1.5 2 | menu "scale:" "now: $sc" 0 $W2)
       if [ -n "$r" ]; then
         local pick; pick=$(printf '%s\n' 1 1.25 1.5 2 | sed -n "$((r + 1))p")
         apply_ext "" "" "$pick"
       fi ;;
    3) if [ "$cur" = 1 ]; then
         notify-send "project" "switch to Extend first to move the screen"
       else
         local r
         r=$(printf '%s\n' "Right of laptop" "Left of laptop" "Above laptop" "Below laptop" | menu "position:" "now: $pos" 0 $W2)
         case "$r" in
           0) apply_ext "" "auto-right" ;;
           1) apply_ext "" "auto-left" ;;
           2) apply_ext "" "auto-up" ;;
           3) apply_ext "" "auto-down" ;;
         esac
       fi ;;
    4) local iw=${ires%x*} ih=${ires#*x} best="" w h
       for r in $(resolutions); do
         w=${r%x*}; h=${r#*x}
         if [ $((w * ih)) -eq $((h * iw)) ] && [ "$w" -le "$iw" ]; then best="$r"; break; fi
       done
       if [ -z "$best" ]; then
         notify-send "project" "no matching 16:9 mode, pick one from Resolution"
       else
         apply_ext "${best}@$(best_ref "$best")"
       fi ;;
    5) hyprctl reload; sleep 0.7 ;;
  esac
  return 0
}

main_page() {
  load
  local labels=("PC screen only" "Duplicate" "Extend" "Second screen only")
  local dots="project:" hint="now: ${labels[$cur]}"
  if [ "$active" = 1 ]; then dots="project ●○:"; hint="now: ${labels[$cur]}   space: screen settings"; fi
  local choice rc
  choice=$(printf '%s\n' "${labels[@]}" | menu "$dots" "$hint" "$cur" $W1 -kb-custom-1 space)
  rc=$?
  if [ "$rc" = 10 ]; then
    if [ "$active" = 1 ]; then return 10; fi
    return 0
  fi
  if [ -z "$choice" ]; then return 1; fi
  if [ -z "$ext" ] && [ "$choice" != "0" ]; then
    notify-send "project" "no second screen detected"
    return 1
  fi
  hyprctl reload
  sleep 0.7
  case "$choice" in
    0) if [ -n "$ext" ]; then hyprctl eval "hl.monitor({ output = \"$ext\", disabled = true })"; fi ;;
    1) hyprctl eval "hl.monitor({ output = \"$ext\", mode = \"preferred\", position = \"auto\", scale = 1, mirror = \"$INT\" })" ;;
    2) ;;
    3) hyprctl eval "hl.monitor({ output = \"$ext\", mode = \"preferred\", position = \"0x0\", scale = 1 })"
       sleep 0.5
       hyprctl eval "hl.monitor({ output = \"$INT\", disabled = true })" ;;
  esac
  return 1
}

page=1
while true; do
  if [ "$page" = 1 ]; then main_page; rc=$?; else settings_page; rc=$?; fi
  if [ "$rc" = 10 ]; then
    if [ "$page" = 1 ]; then page=2; else page=1; fi
  elif [ "$rc" = 1 ]; then
    exit 0
  fi
done
