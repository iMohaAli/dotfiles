#!/bin/sh
P="$HOME/.config/waybar/popup.sh"
G=$(printf '\xef\x80\x93')
PP=/sys/firmware/acpi/platform_profile
b=$(ls -d /sys/class/power_supply/BAT* | head -n1)
cur=$(cat "$PP" 2>/dev/null)
c=$(printf 'Battery: %s%%\nStatus: %s\nProfile: %s\n%s  Detailed settings' "$(cat $b/capacity)" "$(cat $b/status)" "${cur:-n/a}" "$G" | $P battery:)
case "$c" in
  *Detailed*)
    ( if ! kcmshell6 kcm_energyinfo >/dev/null 2>&1; then systemsettings >/dev/null 2>&1; fi ) &
    ;;
  Profile*)
    choices=$(cat "${PP}_choices" 2>/dev/null)
    list=""
    for p in performance balanced quiet cool; do
      case " $choices " in
        *" $p "*)
          if [ "$p" = "$cur" ]; then list="$list$p  (current)
"; else list="$list$p
"; fi ;;
      esac
    done
    if [ -n "$list" ]; then
      sel=$(printf '%s' "$list" | $P profile:)
      name=${sel%% *}
      if [ -n "$name" ]; then
        if echo "$name" > "$PP" 2>/dev/null; then
          notify-send "power" "profile: $name"
        else
          notify-send "power" "cannot write profile (permissions)"
        fi
      fi
    fi
    ;;
esac
