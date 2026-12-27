#!/bin/bash
#
# Makes Claude Code load pstack from the marketplace file that chezmoi writes.
#
# Claude Code records the folder of each marketplace, and settings.json does not
# correct a record that is already there. A record with a wrong folder stops
# pstack with "cache-miss". Adding the marketplace again replaces the record.
set -euo pipefail

root="$HOME/.claude/pstack-marketplace"
file="$root/.claude-plugin/marketplace.json"
record="$HOME/.claude/plugins/known_marketplaces.json"
claude="$HOME/.local/bin/claude"

[ -f "$file" ] && [ -x "$claude" ] && command -v jq >/dev/null || exit 0

if [ -f "$record" ] && jq -e --arg root "$root" --arg file "$file" \
  '.["pstack-claude"] | .installLocation == $root and .source.path == $file' \
  "$record" >/dev/null; then
  exit 0
fi

# A failure here must not stop chezmoi apply. The next apply tries again.
"$claude" plugin marketplace add "$file" ||
  echo "Cannot register the pstack marketplace, so Claude Code does not load pstack" >&2
