#!/usr/bin/env bash

# `pane-tint.sh tint` to create file for .wezterm.lua to check for
# `pane-tint.sh reset` to clear it

filedir="$HOME/.pane-tint"
filename="state-${WEZTERM_PANE:-global}"

mkdir -p "$filedir"

if [ "$1" = "reset" ]; then
	rm -f "$filedir/$filename"
else
	touch "$filedir/$filename"
fi
