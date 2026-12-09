#!/bin/sh
set -eu

# The installer keeps its own copy in ~/.local/bin and updates the app with a user timer.
# Its cowork and links subcommands need dnf and /usr/local, so they fail on an atomic image.
[ -e "$HOME/.local/lib/claude-desktop/.deb-version" ] && exit 0

# Pinned by hand: Renovate cannot update the checksum. Only a new host downloads it,
# so update both values when this version stops installing.
version=v1.4.0
sha256=01c29cac3e75437e5dc8fe5ae12430585fc487ab7e1b4de726627ebc96f6aa97

work="$(mktemp -d)"
trap 'rm -rf "$work"' EXIT
curl --proto '=https' -fsSL -o "$work/claude-desktop-rpm" \
    "https://github.com/ajithakdev/claude-desktop-rpm/releases/download/$version/claude-desktop-rpm.sh"
echo "$sha256  $work/claude-desktop-rpm" | sha256sum --check --quiet
bash "$work/claude-desktop-rpm" install
