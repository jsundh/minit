#!/bin/sh
set -eu

fish=/home/linuxbrew/.linuxbrew/bin/fish
user="$(id -un)"

if [ "$(getent passwd "$user" | cut -d: -f7)" != "$fish" ]; then
    sudo usermod --shell "$fish" "$user"
fi
