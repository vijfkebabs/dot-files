#!/usr/bin/env bash
set -euo pipefail

wallpaper_link="${HOME}/.config/qutebrowser/startpage/current-wallpaper"

if ! wallpaper="$(readlink -e -- "$wallpaper_link")"; then
    printf 'Could not resolve saved wallpaper: %s\n' "$wallpaper_link" >&2
    exit 1
fi

if [[ ! -f "$wallpaper" || ! -r "$wallpaper" ]]; then
    printf 'Saved wallpaper is not a readable file: %s\n' "$wallpaper" >&2
    exit 1
fi

for ((attempt = 0; attempt < 50; attempt++)); do
    if awww query >/dev/null 2>&1; then
        awww img "$wallpaper" --transition-type fade
        exit
    fi
    sleep 0.2
done

printf 'awww daemon did not become ready; could not restore %s\n' "$wallpaper" >&2
exit 1
