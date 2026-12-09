Follow the repository's own commit and branch rules. The preferences below apply where it has
none.

## Commits

- Each commit is one complete change.
- Write the subject in the imperative with a capitalized first word, after whatever prefix the
  repository uses. The body says why the change is needed and names what was not verified.
- Stage only the files you changed, by path, and check afterwards that the commit contains exactly
  what you meant. Other sessions and untracked local files share the working tree.

## History

- Keep the history clean and linear.
- Fold a correction into the commit it belongs to, by amending or with a fixup and an autosquash
  rebase, whenever that commit can still be rewritten: it is unpushed, or it is on a branch that
  may be force-pushed.
- Give the correction its own commit when the target is already on a shared branch such as a
  pushed `main`, or when it is substantial enough to stand on its own.
- Rebase instead of merging. Bring a branch up to date by rebasing it onto its base, pull with
  rebase, and land a branch by rebase or fast-forward so that no merge commit is created.

## Pushing

- Push `main` only when asked.
- Push a rewritten branch with `--force-with-lease`, never with `--force`.
- Never rewrite a pushed `main`.
