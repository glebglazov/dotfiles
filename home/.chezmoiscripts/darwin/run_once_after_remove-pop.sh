#!/bin/bash
# pop runs only on the remote box now. This removes the program from a Mac,
# with its background process, its config and the hooks that it set in the
# running tmux server. The data in ~/.local/share/pop stays.
set -uo pipefail

pkill -f "^$HOME/.local/bin/pop pane monitor-start" || true

if tmux info >/dev/null 2>&1; then
  tmux show-hooks -g | sed -n 's/^\([^ ]*\) run-shell "pop pane .*/\1/p' | while read -r hook; do
    tmux set-hook -gu "$hook"
  done
fi

rm -f "$HOME/.local/bin/pop" "$HOME/.config/pop/config.toml"
rmdir "$HOME/.config/pop" 2>/dev/null || true
