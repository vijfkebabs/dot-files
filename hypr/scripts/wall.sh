#!/bin/bash
wall="$1"
awww img "$wall" --transition-type grow
wallust run "$wall"
hyprctl reload