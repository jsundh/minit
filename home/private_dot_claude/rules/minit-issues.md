`~/src/minit` owns the user environment: dotfiles, Homebrew packages, fish configuration and the
rules and skills under `~/.claude/`. Those files in `$HOME` are chezmoi targets: a hand edit
to one makes the daily update fail, and the manual apply that resolves it discards the edit.

When work in another repository shows a gap in that environment (a missing tool, a setting changed
by hand, a correction from the user that applies in every repository), finish the task first. Then
record the gap as an issue in `jsundh/minit`:

1. Search the open issues with `gh issue list --repo jsundh/minit --search '<keywords>'`.
2. Show the user the full text of the comment or issue and wait for approval. Approval of one
   text does not cover the next.
3. Comment on the issue that covers the gap, or create one with
   `gh issue create --repo jsundh/minit`.
4. Name the issue in one line of the reply.

minit is public. Describe only the gap and the change that would close it. Leave out names, paths
and details of the repository the gap was found in.

Edit minit or one of its targets from another repository only when the user asks for it.
