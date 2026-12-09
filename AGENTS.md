# AGENTS.md

## Repository

minit manages the per-user environment (dotfiles, Homebrew packages, fish plugins, SSH/Git identity via 1Password, login shell, per-user desktop settings) with [chezmoi](https://www.chezmoi.io/). The repo at `~/src/minit` is the chezmoi source directory.

It is the complement to `../my-bluefin`, which builds the OS images. The split:

- **my-bluefin**: anything baked into the image: system packages (including 1Password, `op` and Homebrew itself), `/usr` and `/etc` content, system services, system-wide defaults, and anything needed before a user logs in.
- **minit**: anything living in `$HOME` or needing the logged-in user: dotfiles, Homebrew packages, user systemd units, per-user desktop settings, values fetched from 1Password and the system state built from them (the SMB mounts in `/etc/fstab`).

Target systems: Bluefin DX (GNOME) and Bazzite DX (KDE Plasma).

Only Linux is supported today, but keep OS-specific parts guarded (`.chezmoiscripts/linux/`, `.chezmoi.os` in `.chezmoiignore`) so another OS can be added. Don't assume GNOME: desktop-specific files and scripts must be skipped on the other desktop.

## Usage and validation

```sh
chezmoi diff                              # what apply would change
chezmoi apply --dry-run --verbose         # same, including scripts that would run
chezmoi apply                             # real apply
chezmoi execute-template < home/<file>    # render one template
chezmoi data                              # template data
chezmoi managed --include all             # managed targets and scripts for this host
uvx pre-commit run --all-files            # YAML, whitespace, shellcheck, links, rendering
```

There is no test suite. A Claude Code hook in `.claude/` runs pre-commit on each file after an edit and reports failures; the link check in `tools/check-md-links.py` covers relative targets and heading anchors only. A change is verified with `chezmoi diff` against the live home directory and finally by applying it. `chezmoi apply` modifies the live home directory, runs scripts with side effects (`brew bundle`, `fisher update`, `sudo usermod`, `systemctl --user mask`, the `/etc/fstab` edit for SMB mounts, the Claude Desktop install) and may trigger 1Password or sudo prompts, so ask before running a real apply unless the request or an earlier go-ahead for the task covers it. A go-ahead also covers rerunning the apply after fixing a failure. Dry runs and `diff` are fine.

To check a change without touching `$HOME`, point `--destination` (and `--persistent-state`) at a scratch directory; add `--exclude scripts` to any apply there, since scripts act on the real system. Desktop detection follows the running system. `tools/check-render.sh`, which pre-commit and CI run, renders the source state once more per desktop with a stub of its shell on `PATH`; it catches template errors, and a desktop-specific change still needs an apply on a host with that desktop. Templates that read 1Password fail without approval; `--skip-secrets` skips them, so the render check does not cover them and they need a manual `chezmoi execute-template`.

## Architecture

- `.chezmoiroot` points chezmoi at `home/`. Everything outside `home/` (docs, tooling) is not part of the source state.
- `home/.chezmoi.toml.tmpl` renders `~/.config/chezmoi/chezmoi.toml` on `chezmoi init`: `sourceDir`, the repo root, so plain `chezmoi` commands find it. Personal values that must not be committed, such as the Git identity, come from 1Password at apply time.
- `home/.chezmoidata/1password.yml` holds the 1Password item UUIDs shared by all hosts (`onepassword.sshKeys`, `onepassword.gitSigningKey`, `onepassword.general`, `onepassword.nas`).
- `home/.chezmoiignore` skips targets by OS and by the installed desktop.
- `home/.chezmoitemplates/ssh-public-key` reads the public key of a 1Password SSH key item; `1password-field` reads a field by section and label.
- `home/dot_homebrew/Brewfile` becomes `~/.homebrew/Brewfile`, which `brew bundle --global` reads, and lists every formula, tap and uv tool.
- `home/private_dot_claude/` holds the user-level Claude Code rules (`~/.claude/rules/`) and skills (`~/.claude/skills/`). The `adopt-conventions` skill symlinks its two tooling files to `tools/check-md-links.py` and `.claude/hooks/post-edit-check.sh` in this checkout, so each exists once.
- The file managers rewrite their bookmark files (`~/.config/gtk-3.0/bookmarks` for GNOME and GTK file dialogs, `~/.local/share/user-places.xbel` for KDE), so `modify_` scripts edit them in place: each moves the `shown` entries of `home/.chezmoidata/bookmarks.yml` after the last XDG user directory, drops the `removed` ones and keeps every other entry. As a plain managed file, each would stop `minit-update` after the first change in the sidebar. A missing file is left for the desktop to create with its defaults; the next apply adds the entries. `home/dev/`, `src/` and `tmp/` hold only a `.keep` file, so chezmoi creates them empty.
- fish configuration lives in `~/.config/fish/conf.d/*.fish` and `functions/`. fish runs all conf.d snippets (user, image vendor and fisher plugin ones, sorted by name) before `config.fish`. The image's `ublue-brew.fish` moves Homebrew to the end of `PATH`, so `config.fish` holds what must come last: the `PATH` setup (Homebrew shellenv, `~/.local/bin`) and the aliases, which would otherwise apply inside vendor snippets that run later. conf.d snippets call Homebrew binaries by absolute path. `fish_plugins` pins every plugin, fisher included, to a full commit SHA, and the fisher script bootstraps fisher from that commit. fisher rewrites the file after each run and ignores lines containing spaces, so it holds no comments.
- `home/.chezmoiscripts/linux/` holds `run_onchange_after_` scripts, run in name order after files are written: Brewfile install, login shell, fisher sync, GCR agent masking, Claude Desktop install, update timer, SMB mounts. Scripts that should follow a file embed its hash in a comment (`{{ include "<source path>" | sha256sum }}`). Desktop-specific scripts go into `linux/gnome/` or `linux/kde/`; `kde/` sets the virtual desktops and workspace shortcuts and needs a running Plasma session.
- The SMB mounts script reads the shares of `onepassword.nas` and owns only the block between its `# BEGIN`/`# END minit smb mounts` markers in `/etc/fstab`. The mounts stay in `/etc/fstab` instead of separate mount units: KDE's Baloo indexer skips a network share only when Solid finds it there, and Solid sees an automount that is not yet mounted only in `/etc/fstab`.
- `minit-update.timer` runs `~/.local/libexec/minit-update` daily and after login: it fast-forwards the repo over HTTPS to a signed upstream commit and runs `chezmoi apply --skip-secrets`, so scripts must work without a terminal and without prompts. It skips the run while `home/` has uncommitted changes. Templates that read 1Password are only applied by a manual `chezmoi apply`; a run that changes one of them sends a notification asking for one, before its own apply.

## Conventions

- Follow `.editorconfig` for formatting.
- Change the source in `home/`, never a target in `$HOME`: `chezmoi apply` asks whether to overwrite an edited target, and `minit-update` fails on it, so the host stops updating until a manual apply resolves it. Changes to `home/.chezmoi.toml.tmpl` reach `~/.config/chezmoi/chezmoi.toml` only through `chezmoi init`.
- Keep scripts plain POSIX `sh` and idempotent. If a script must be a template, keep template directives in comment lines or quoted heredoc bodies so shellcheck still applies.
- Prefer a managed file over a script; use a script only for actions that are not files.
- Never commit personal identifiers (name, email, hostname). 1Password item UUIDs go into `1password.yml`.
- Exit early when a script has nothing to do, so the action itself stays unindented.
- A shared template in `.chezmoitemplates/`, a data key or a shell function needs more than one consumer, or must hide something harder than its own call. Inline a single trivial use.
- Write a comment only for a constraint or non-obvious fact the code cannot show, in one or two short lines of American English. A comment describes the code as it is: what changed and why goes in the commit message.
- Pin a dependency to a commit, exact version or checksum. Renovate keeps the pins it can find current (fish plugins, pre-commit hooks, workflow actions and tool versions marked `# renovate:`); a pin it maintains needs no comment.
- Beside a manual version pin or workaround, state why it is needed and what makes it removable.

## Documentation

Documentation records what a reader needs to act safely and cannot recover quickly from the files themselves. Write it as concise technical guidance for whoever next changes or operates the repo: every sentence changes a decision or an action. Verify each claim against the files and delete one that has no support.

- State each fact once, under its owner, and link to it from elsewhere:
  - `README.md` owns setting up a machine, updates and the how-to for common changes.
  - `AGENTS.md` owns validation, the constraints behind the layout and the rules for changing the repo.
  - A comment owns a constraint on the code beside it.
  - A commit message owns the rationale and history of a change.
- Keep constraints and rationale that limit future changes, hazards, ordered procedures, and state the repo cannot declare (1Password settings, what the image must provide).
- Leave out what a file plainly shows (the formulae in the Brewfile, the aliases, a unit's schedule) and anything the chezmoi, Homebrew or fish documentation already covers.
- Describe current behavior in the present tense. Former layouts, finished migrations and abandoned approaches belong in commit messages; an unimplemented design belongs in a plan.
- Use plain words and short, direct declarative sentences, with one term per thing throughout. Put the rule before its explanation. Keep links to repository files relative. Leave out placeholder text, closing summaries and `X, not Y` punchlines, which leave the negated half vague.
- A functional change includes a pass over `README.md` and `AGENTS.md` for every path, command, script, host or behavior it makes stale. Fix drift found on the way in the same change.

### Plans

A plan is temporary working state in an untracked `PLAN.md`. Write one when asked or when planning must survive a session. Never commit it.

## Issues

GitHub issues are the backlog. Capture durable follow-up work in an issue, after checking for an existing one, and update or close affected issues as work advances. Creating and maintaining issues in this repository needs no confirmation. A change the user asks for directly needs no issue.

- The repository is public: an issue or comment holds no personal identifiers and no names, paths or details of another repository.
- Work an issue with the `work-issue` skill.
- `home/private_dot_claude/rules/minit-issues.md` makes agents working in other repositories file gaps in the user environment here.

## Commits

- Commit messages follow [Conventional Commits](https://www.conventionalcommits.org/) with a capitalized subject, e.g. `fix: Guard GCR masking on hosts without the unit`.
- The body says why the change is needed. Name each desktop the change was not run on.
- Commit a change once it is verified. Stage only the files you changed, by path: the working tree holds untracked local files, and the repository is public.
- Reference an issue with a `Refs #<n>` line at the end of the body. Closing an issue is a deliberate step, never a side effect of a commit.
- Fold a small correction into the unpushed commit it belongs to instead of adding a fixup commit.
- Land a Renovate pull request with the `land-renovate` skill, never on GitHub ([why](README.md#dependency-updates)).
- Never push `main`; the user does that. Every host fast-forwards to `origin/main` and applies it within a day, and stops updating while the tip of `origin/main` is not signed by a key in its allowed signers.
