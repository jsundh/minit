#!/bin/sh
# PostToolUse hook: run pre-commit on the edited file and hand failures to the agent.
set -u

# The desktop session's PATH has no Homebrew.
PATH="/home/linuxbrew/.linuxbrew/bin:$PATH"

file=$(jq -r '.tool_input.file_path // empty')
[ -f "$file" ] || exit 0
root=$(git -C "$(dirname "$file")" rev-parse --show-toplevel 2>/dev/null) || exit 0
[ -f "$root/.pre-commit-config.yaml" ] || exit 0
cd "$root" || exit 0

# Fixing hooks exit nonzero when they modify the file; a clean second run means fixed.
out=$(uvx pre-commit run --files "$file" 2>&1) && exit 0
out=$(uvx pre-commit run --files "$file" 2>&1) && exit 0

# The client feeds this to the model verbatim.
printf 'pre-commit failed for %s:\n%s\n' "$file" "$out" | head -n 200 >&2
exit 2
