#!/bin/bash
#
# Installs the shared company skills that my own skills use, on a machine where
# tdg has not installed them. It runs on each apply, so a machine that cannot
# reach the repository yet gets them on a later one.
#
# It never changes a skill that is there. tdg installs each skill as a symlink
# into its store, so any file, folder or link with the name counts, a broken
# link too. To get a newer copy of a skill that this script installed: change
# the commit, delete the skill's folder, and apply.
set -euo pipefail

repo="tripledotstudios/tdg-ai"
commit="f88b47dd0d712ab4195480ef58d5334825219de8"
paths=(
  skills/community/kunchenguid/lavish
  skills/backend/matt-pocock/code-review
  skills/backend/matt-pocock/wait-what
  skills/backend/matt-pocock/writing-for-agents
  plugins/community/humanlayer/show-me
)

skills="$HOME/.agents/skills"
tdg_lock="$HOME/.config/tdg/skills-lock.json"

present() { [ -e "$skills/$1" ] || [ -L "$skills/$1" ]; }

# tdg may own a skill whose link is missing for now. A folder of ours would
# then block tdg from putting the link back.
owned_by_tdg() { [ -f "$tdg_lock" ] && grep -q "\"$1\"[[:space:]]*:" "$tdg_lock"; }

missing=()
for path in "${paths[@]}"; do
  name="${path##*/}"
  present "$name" || owned_by_tdg "$name" || missing+=("$path")
done
[ "${#missing[@]}" -gt 0 ] || exit 0

mkdir -p "$skills"
# Next to the skills folder, so each mv below is one rename on one disk.
tmp="$(mktemp -d "$HOME/.agents/.shared-skills.XXXXXX")"
trap 'rm -rf "$tmp"' EXIT

# A failure here must not stop chezmoi apply: a new machine has no GitHub
# login yet.
if ! gh api "repos/$repo/tarball/$commit" > "$tmp/repo.tar.gz" ||
   ! mkdir "$tmp/repo" ||
   ! tar -xzf "$tmp/repo.tar.gz" -C "$tmp/repo" --strip-components 1; then
  echo "Cannot download $repo, so these skills are not installed: ${missing[*]##*/}" >&2
  echo "Run chezmoi apply again when gh can read that repository." >&2
  exit 0
fi

for path in "${missing[@]}"; do
  name="${path##*/}"
  if [ ! -d "$tmp/repo/$path" ]; then
    echo "$repo has no $path at $commit" >&2
    continue
  fi
  rm -rf "$tmp/repo/$path/.tdg-ai"
  # Again, because tdg can install a skill during the download.
  if present "$name"; then continue; fi
  mv "$tmp/repo/$path" "$skills/$name"
  echo "Installed the $name skill"
done
