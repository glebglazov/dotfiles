#!/bin/sh
set -eu

command -v tomato >/dev/null && exit 0

if [ "$(uname -s)" != Linux ]; then
    # Homebrew loads a third-party tap's formula only once it is trusted.
    if brew trust --help >/dev/null 2>&1; then
        brew trust --formula ceejbot/tap/tomato
    fi
    brew install ceejbot/tap/tomato
    exit 0
fi

# The ceejbot/tap formula fails on Linux: the Linux tarball nests the binary
# at target/release/tomato, but the formula installs "tomato" from the top level.
version=1.1.0
sha256=a3f9e5b2701a0d9bfd06745d61ab9fd7bc651e219dfddea4a08e47b4c3656b28
tarball=tomato-x86_64-unknown-linux-gnu.tar.gz

tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT

curl -fsSL -o "$tmp/$tarball" \
    "https://github.com/ceejbot/tomato/releases/download/v$version/$tarball"
echo "$sha256  $tmp/$tarball" | sha256sum -c - >/dev/null
tar xzf "$tmp/$tarball" -C "$tmp" target/release/tomato
mkdir -p "$HOME/.local/bin"
install -m 755 "$tmp/target/release/tomato" "$HOME/.local/bin/tomato"
