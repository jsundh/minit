#!/bin/sh
# Render the source state with a dry run into a scratch directory: once as is, and once
# per desktop binary that home/.chezmoiignore looks up, with a stub of it on PATH.
# Scripts are rendered and never run; templates that read 1Password are skipped.
set -eu

src="$(cd "$(dirname "$0")/.." && pwd)"
work="$(mktemp -d)"
trap 'rm -rf "$work"' EXIT

cat >"$work/chezmoi.toml" <<TOML
sourceDir = "$src"

[data.git]
name = "Check"
email = "check@example.invalid"
TOML

render() {
    chezmoi apply --dry-run --skip-secrets --no-tty --force \
        --config "$work/chezmoi.toml" --destination "$work/home" \
        --persistent-state "$work/state.boltdb" --cache "$work/cache"
}

render
echo "render: ok"

binaries="$(sed -n 's/.*lookPath "\([^"]*\)".*/\1/p' "$src/home/.chezmoiignore")"
for binary in $binaries; do
    mkdir -p "$work/stub-$binary"
    printf '#!/bin/sh\n' >"$work/stub-$binary/$binary"
    chmod +x "$work/stub-$binary/$binary"
    PATH="$work/stub-$binary:$PATH" render
    echo "render with $binary: ok"
done
