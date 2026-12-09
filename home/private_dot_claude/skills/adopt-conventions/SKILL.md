---
name: adopt-conventions
description: Write or update a repository's agent rules (AGENTS.md) from the user's personal baseline for documentation, code, commits and plans, sized to the repository. Use when asked to set up agent rules in a repository, bring the usual conventions over, or compare a repository's rules with the baseline.
---

# Adopt conventions

Give a repository its own condensed agent rules, derived from [the baseline](baseline.md). The
baseline is a menu. The result is a short text that belongs to the target repository and names its
real files, tools and hazards.

## Process

1. Read the target: its agent rules, README, lint and formatter configuration, the scripts or
   entry points, and the last ten commit messages. Note its size, its toolchain, whether it is
   public, and what a push or merge sets in motion.
2. Read [the baseline](baseline.md) and the rule files it points to. Sort each rule into one of three groups: applies as written,
   applies once restated in the repository's terms, or does not earn its place in a repository
   of this size. Most small repositories keep well under half.
3. Write the rules into `AGENTS.md`, in the file's existing structure and line-wrapping style.
   Restate each kept rule with the repository's own nouns: its files in the ownership list, its
   generated or self-evident content in the leave-out list, its deployment consequence beside the
   push rule. Merge into existing sections before adding new ones.
4. Fix a sentence the new rules contradict when one phrase does it. Report every larger violation
   (a fact stated in two files, a layout that differs from the list below) and leave it in place:
   choosing the owner is the user's decision, and a move breaks links, CI paths and deployed
   references.
5. Run the repository's own checks on the files you changed.
6. Report what was adopted, what was left out and why, each rule you added that the baseline does
   not contain, and the violations from step 4. Offer the tooling below. Commit following the
   repository's commit rules.

## Layout

Follow this for files you create:

- `AGENTS.md` at the root, with `CLAUDE.md` as a symlink to it.
- `.editorconfig` at the root: UTF-8, LF, final newline, no trailing whitespace except in
  Markdown, four spaces, two in YAML and JSON.
- Shipped content in named directories; the root itself holds only documentation and
  configuration files.
- Repository tooling in `tools/`, agent tooling in `.claude/` (`.agents/` only when several agent
  clients share it).

## A repository without agent rules

Write the orientation first, from what the repository shows: what it is for and where its
boundary with neighboring repositories lies, the commands that validate a change and which of
them have side effects, and the constraints behind the layout that a reader cannot see in the
files. Give each validation command in the form whose output stays short, such as a quiet flag
with one line per failure, and say how to get the detail for a single failure. Then continue with
step 2.

## Comparing an existing adoption

When the repository already carries rules from the baseline, report the differences in both
directions: baseline rules it lacks that would now fit, and local rules worth promoting into the
baseline. Change nothing until the user picks.

## Tooling

Offer these separately from the rules. Skip one when the repository already has an equivalent.

- **Markdown link check.** `check-md-links.py` in this directory fails on a relative link or
  heading anchor that does not resolve in a tracked `.md` file. Copy it to `tools/` and register
  it in `.pre-commit-config.yaml`:

  ```yaml
  - repo: local
    hooks:
      - name: Check markdown links resolve
        id: check-md-links
        entry: python tools/check-md-links.py
        language: python
        pass_filenames: false
        # A link breaks when its target moves, in commits touching no markdown.
        always_run: true
  ```

- **Post-edit check.** `post-edit-check` in this directory is a Claude Code `PostToolUse` hook
  that runs `uvx pre-commit run --files` on each edited file and returns failures to the agent.
  It needs a `.pre-commit-config.yaml`, `uvx` and `jq`. Copy it to
  `.claude/hooks/post-edit-check.sh` and register it in `.claude/settings.json`:

  ```json
  {
    "hooks": {
      "PostToolUse": [
        {
          "matcher": "Edit|Write",
          "hooks": [
            {
              "type": "command",
              "command": "sh \"$CLAUDE_PROJECT_DIR/.claude/hooks/post-edit-check.sh\"",
              "timeout": 180,
              "statusMessage": "Running pre-commit on the edited file"
            }
          ]
        }
      ]
    }
  }
  ```

  A whole-repository check that takes more than a few seconds makes every edit slow. Exclude it in
  the copied script with pre-commit's `SKIP` variable and leave it to commit time. A fixing hook
  that deletes code, such as a linter removing an import that is unused halfway through a series
  of edits, needs a report-only variant for this hook.

- **Documentation reviewer.** `documentation-reviewer.md` in this directory is a report-only
  Claude Code agent that checks changed documentation against the implementation and the
  repository's documentation rules. Offer it to a repository with more documentation than a README
  and agent rules. Copy it to `.claude/agents/`, and add a line to the agent rules that makes a
  material documentation change a standing request to run it.

- **Issue workflow.** `work-issue.md` in this directory is a template for a skill that works a
  GitHub issue from reading it to closing it. Offer it to a repository that keeps its backlog in
  GitHub issues. Copy it to `.claude/skills/work-issue/SKILL.md`, resolve each `> Adapt:` note
  from the repository's rules and delete the notes. Keep it a project skill: a personal skill of
  the same name shadows the project one in every repository.

Test each piece once after adding it: plant a broken link, edit a file so that a check fails, and
confirm the failure is reported.
