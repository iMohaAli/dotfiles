#!/bin/sh
exec rofi -dmenu -no-custom -p "$1" -theme-str 'window { location: northeast; anchor: northeast; x-offset: -8px; y-offset: 40px; width: 340px; } listview { lines: 8; fixed-height: false; }'
