#!/bin/sh

set -e # -e: exit on error

if [ ! "$(command -v chezmoi)" ]; then
  bin_dir="$HOME/.local/bin"
  chezmoi="$bin_dir/chezmoi"
  if [ "$(command -v curl)" ]; then
    sh -c "$(curl -fsSL https://git.io/chezmoi)" -- -b "$bin_dir"
  elif [ "$(command -v wget)" ]; then
    sh -c "$(wget -qO- https://git.io/chezmoi)" -- -b "$bin_dir"
  else
    echo "To install chezmoi, you must have curl or wget installed." >&2
    exit 1
  fi
else
  chezmoi=chezmoi
fi

# POSIX way to get script's dir: https://stackoverflow.com/a/29834779/12156188
script_dir="$(cd -P -- "$(dirname -- "$(command -v -- "$0")")" && pwd -P)"

# The private submodule clones over SSH. On a new Mac, no SSH key is on disk
# yet: chezmoi writes it, or the vakhter gateway holds it. When the current
# agent has no key, use the 1Password SSH agent, which has the GitHub key.
op_agent="$HOME/Library/Group Containers/2BUA8C4S2C.com.1password/t/agent.sock"
if [ -S "$op_agent" ] && ! ssh-add -l >/dev/null 2>&1; then
  echo "Using the 1Password SSH agent for GitHub."
  export SSH_AUTH_SOCK="$op_agent"
fi

# Only the first run clones the submodule. A later run would check out the
# commit that this repository records, and move a submodule that is ahead.
[ -e "$script_dir/home/literal_private/.git" ] || git -C "$script_dir" submodule update --init
# exec: replace current process with chezmoi init
exec "$chezmoi" init --apply "--source=$script_dir"
