---
name: work-issue
description: Work a GitHub issue in this repository from reading it to closing it, with the change committed on local main. Use when asked to work, start, pick up, tackle, resolve, finish or close out an issue.
---

# Work issue

Work in the primary checkout on `main`, with no branch and no pull request. Every host
fast-forwards only to commits signed by the user, and a commit that GitHub's merge
buttons create carries GitHub's signature. The user pushes `main`, and each host applies
it within a day.

The working tree may hold other sessions' uncommitted work: never stash, reset or
discard it, and never switch branches.

## 1. Read the issue

```sh
gh issue view <n> --comments
```

An issue records what was true when it was written, and one filed from another
repository describes a gap seen there. Verify each claim against `home/` and the live
system (`chezmoi managed --include all`, `chezmoi diff`). Treat a proposed implementation
as input.

Report and stop when the issue is stale or already solved, or when the change belongs in
the image (see the split in [AGENTS.md](../../../AGENTS.md#repository)).

## 2. Plan

State the files to change, the validation, whether a real `chezmoi apply` is needed and
which prompts it triggers (sudo, 1Password), and each desktop the change cannot be run
on from this host.

Wait for the user's confirmation before building, unless the issue already holds an
agreed plan or the user asked for the issue to be worked autonomously. A confirmed plan
that names the apply is the go-ahead for it.

## 3. Build and validate

Change the source in `home/` following [AGENTS.md](../../../AGENTS.md#conventions), then:

```sh
uvx pre-commit run --all-files
chezmoi diff
```

Run the apply the plan named and check the result on the live system. Include the pass
over `README.md` and `AGENTS.md` for everything the change makes stale.

## 4. Commit

Stage only the files of this change, by path. Commit on `main` following the
[commit rules](../../../AGENTS.md#commits), with a `Refs #<n>` line at the end of the body.
The commit is signed; 1Password asks the user to approve it.

## 5. Close

Post a wrap-up comment: the result, how it was verified, each desktop it was not run on,
and that the commit reaches the hosts once the user pushes `main`. The repository is
public, so follow the [issue rules](../../../AGENTS.md#issues) for what a comment may hold.

Close the issue with `gh issue close <n>`. Leave it open when work remains, such as an
apply on the other desktop, and name that work in the comment.

Record follow-up work in its own issue. Tell the user which commit is ready on `main` and
that pushing is theirs.
