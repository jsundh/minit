# AGENTS.md

## Repository

minit manages the per-user environment (dotfiles, Homebrew packages, fish plugins, SSH/Git identity via 1Password, login shell, later per-user desktop settings) with [chezmoi](https://www.chezmoi.io/). The repo at `~/src/minit` is the chezmoi source directory.

It is the complement to `../my-bluefin`, which builds the OS images. The split:

- **my-bluefin**: anything baked into the image: system packages (including 1Password, `op` and Homebrew itself), `/usr` and `/etc` content, system services, system-wide defaults, and anything needed before a user logs in.
- **minit**: anything living in `$HOME` or needing the logged-in user: dotfiles, Homebrew packages, user systemd units, per-user desktop settings, values fetched from 1Password.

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
uvx pre-commit run --all-files            # YAML, whitespace, shellcheck
```

There is no test suite. A change is verified with `chezmoi diff` against the live home directory and finally by applying it. `chezmoi apply` modifies the live home directory, runs scripts with side effects (`brew bundle`, `fisher update`, `sudo usermod`, `systemctl --user mask`, the Claude Desktop install) and may trigger 1Password or sudo prompts, so ask before running a real apply. Dry runs and `diff` are fine.

To check a change without touching `$HOME`, point `--destination` (and `--persistent-state`) at a scratch directory; add `--exclude scripts` to any apply there, since scripts act on the real system. Desktop detection follows the running system, so check desktop-specific parts on a host with that desktop. Templates that read 1Password fail without approval; `--skip-secrets` skips them.

## Architecture

- `.chezmoiroot` points chezmoi at `home/`. Everything outside `home/` (docs, tooling) is not part of the source state.
- `home/.chezmoi.toml.tmpl` renders `~/.config/chezmoi/chezmoi.toml` on `chezmoi init`: `sourceDir` (the repo root, so plain `chezmoi` commands find it) and `data.git.name`/`data.git.email` (prompted once, never committed).
- `home/.chezmoidata/1password.yml` holds the 1Password item UUIDs shared by all hosts (`onepassword.sshKeys`, `onepassword.gitSigningKey`).
- `home/.chezmoiignore` skips targets by OS and by the installed desktop.
- `home/.chezmoitemplates/ssh-public-key` reads the public key of a 1Password SSH key item.
- `home/dot_homebrew/Brewfile` becomes `~/.homebrew/Brewfile`, which `brew bundle --global` reads, and lists every formula, tap and uv tool.
- fish configuration lives in `~/.config/fish/conf.d/*.fish` and `functions/`. fish runs all conf.d snippets (user, image vendor and fisher plugin ones, sorted by name) before `config.fish`. The image's `ublue-brew.fish` moves Homebrew to the end of `PATH`, so `config.fish` holds what must come last: the `PATH` setup (Homebrew shellenv, `~/.local/bin`) and the aliases, which would otherwise apply inside vendor snippets that run later. conf.d snippets call Homebrew binaries by absolute path.
- `home/.chezmoiscripts/linux/` holds `run_onchange_after_` scripts, run in name order after files are written: Brewfile install, login shell, fisher sync, GCR agent masking, Claude Desktop install, update timer. Scripts that should follow a file embed its hash in a comment (`{{ include "<source path>" | sha256sum }}`). Desktop-specific scripts go into `linux/gnome/` or `linux/kde/`; `kde/` sets the virtual desktops and workspace shortcuts and needs a running Plasma session.
- `minit-update.timer` runs `~/.local/libexec/minit-update` daily and after login: it fast-forwards the repo over HTTPS to a signed upstream commit and runs `chezmoi apply --skip-secrets`, so scripts must work without a terminal and without prompts. It skips the run while `home/` has uncommitted changes. Templates that read 1Password are only applied by a manual `chezmoi apply`.

## Conventions

- Follow `.editorconfig` for formatting.
- Keep scripts plain POSIX `sh` and idempotent. If a script must be a template, keep template directives in comment lines so shellcheck still applies.
- Prefer a managed file over a script; use a script only for actions that are not files.
- Never commit personal identifiers (name, email, hostname). 1Password item UUIDs go into `1password.yml`.
- Commit messages follow [Conventional Commits](https://www.conventionalcommits.org/) with a capitalized subject, e.g. `fix: Guard GCR masking on hosts without the unit`.
