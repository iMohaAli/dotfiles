#!/bin/sh
m=$(cat "${XDG_RUNTIME_DIR:-/tmp}/numode" 2>/dev/null || echo ws)
if [ "$m" = icons ]; then echo ICONS; else echo WS; fi
