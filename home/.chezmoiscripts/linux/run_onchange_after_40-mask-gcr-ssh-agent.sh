#!/bin/sh
set -eu

# GCR's agent would otherwise take over SSH_AUTH_SOCK from 1Password.
for unit in gcr-ssh-agent.socket gcr-ssh-agent.service; do
    if systemctl --user list-unit-files "$unit" >/dev/null; then
        systemctl --user mask --now "$unit"
    fi
done
