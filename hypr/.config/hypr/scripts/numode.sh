#!/bin/sh
f="${XDG_RUNTIME_DIR:-/tmp}/numode"
cur=$(cat "$f" 2>/dev/null || echo ws)
if [ "$cur" = ws ]; then echo icons > "$f"; else echo ws > "$f"; fi
pkill -RTMIN+8 waybar
