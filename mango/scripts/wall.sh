#!/bin/bash
wall="$1"
awww img "$wall" --transition-type fade
wallust run "$wall"
# was: hyprctl reload  (0.18 also auto-reloads on config change, so this is a safety net)
command -v mmsg >/dev/null 2>&1 && mmsg dispatch reload_config
