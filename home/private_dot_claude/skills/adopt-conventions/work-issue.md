---
name: work-issue
description: Work a GitHub issue in this repository from reading it to closing it. Use when asked to work, start, pick up, tackle, resolve, finish or close out an issue.
---

# Work issue

> Adapt: state in two or three sentences where the work happens and what a push or merge sets in
> motion. Keep one of the two delivery sections in step 4 and say here why it is the route.

## 1. Read the issue

```sh
gh issue view <n> --comments
```

An issue records what was true when it was written. Verify each claim against the current
repository and, read-only, against the live state. Treat a proposed implementation as input. When
the issue is stale, already solved or superseded, report that and stop.

## 2. Plan

State the files to change, the validation, and every step that acts outside the working tree.
Give the plan in the reply, or post it as an issue comment when the work will span sessions.

Wait for the user's confirmation before building, unless the issue already holds an agreed plan
or the user asked for the issue to be worked autonomously.

## 3. Build and validate

> Adapt: name the validation commands from the agent rules, and the steps that count as live in
> this repository (a deploy, an apply, a change to an external service).

Make the change following the agent rules. Validate as far as offline and read-only tooling
allows. Keep each live step for after the review, in order, unless the confirmed plan covers it.

Include the pass over the documentation the change can make stale.

## 4. Deliver

### On main

> Adapt: keep this section when the repository takes commits straight on `main`.

Work in the primary checkout. Walk the user through the diff when the change is more than a few
lines, then commit on `main` with a `Refs #<n>` line at the end of the body. The user pushes.

### Pull request

> Adapt: keep this section when changes land through pull requests. Name the merge command the
> repository allows.

1. Work on a branch `issue-<n>-<slug>`, cut from local `main` in a worktree under
   `.claude/worktrees/`. Confirm the root with `git rev-parse --show-toplevel` before editing.
2. Commit with a `Refs #<n>` line at the end of the body. Fold a review correction into the
   commit it belongs to.
3. Check that `git log --oneline origin/main..HEAD` lists only this issue's commits. When it
   also lists unpushed commits from local `main`, stop and ask the user to push `main`.
4. Push the branch and open a pull request that summarizes the result and the validation, with
   `Closes #<n>`.
5. A change to the branch after the user's last look needs a new go-ahead before the merge.
6. After the merge, fast-forward `main`, remove the worktree and delete the branch.

## 5. Finish live steps

Run the remaining live steps in order, with the confirmation the agent rules require, and verify
each success criterion. Fold a fix into the commit it belongs to while that commit is unpushed.

## 6. Close

Post a wrap-up comment: the result, how it was verified, and what was not verified. Close the
issue with `gh issue close <n>` unless a merged pull request closed it. Leave it open when work
remains, and name that work in the comment.

Record follow-up work in its own issue, and update other issues the change resolved or
invalidated.
