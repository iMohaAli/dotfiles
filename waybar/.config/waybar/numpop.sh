#!/bin/sh
# Close the previously opened icon popup (if any), then open the requested one.
pid_file="$XDG_RUNTIME_DIR/numpop.pid"
if [ -f "$pid_file" ]; then
    kill -TERM -- -"$(cat "$pid_file")" 2>/dev/null
    sleep 0.15
fi
setsid sh -c 'echo $$ > "$XDG_RUNTIME_DIR/numpop.pid"; exec "$HOME/.config/waybar/$1"' sh "$1" &
