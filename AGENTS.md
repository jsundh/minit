# AGENTS.md

## Repository

minit provisions the per-user environment (dotfiles, CLI tools, shell, SSH/Git identity, desktop settings) on a freshly installed machine, using Ansible against localhost.

It is the complement to `../my-bluefin`, which builds the OS images. The split:

- **my-bluefin**: anything baked into the image: system packages, `/usr` and `/etc` content, system services, system-wide defaults.
- **minit**: anything living in `$HOME` or needing the logged-in user: dotfiles, Homebrew packages, user systemd units, per-user desktop settings, secrets fetched from 1Password.

Target hosts:

- `l25`: Bluefin DX (GNOME).
- `c21`: Bazzite DX (KDE Plasma).
- macOS, where roles support it.

Roles must work on every target or guard the parts that don't apply (OS via `minit_os`, desktop environment where relevant). Don't assume GNOME.

## Usage and validation

```sh
./bootstrap                    # one-time: Homebrew, uv, example minit.yml
./apply                        # run the whole playbook
./apply --tags <role>          # run one role; extra arguments go to ansible-playbook
./apply --check --diff         # dry run
uv run ansible-lint -x 'var-naming[no-role-prefix]'
uv run pre-commit run --all-files
```

There is no test suite. Lint checks style, not behavior; a change is only verified by applying it on a real machine. `./apply` modifies the live home directory of whoever runs it and may trigger 1Password or sudo prompts, so ask before running it without `--check`.

## Architecture

- `bootstrap` and `apply` are POSIX/Bash wrappers sharing `lib/utils.sh`. `apply` syncs the uv environment and Galaxy collections only when `uv.lock` or `.ansible/collections.yml` changed since the commit recorded in `.state`.
- `.ansible/playbook.yml` loads `minit.yml` and includes each role listed in its `_roles`, in order, tagged with the role name.
- `minit.yml` holds the per-machine configuration and is gitignored. `.ansible/example.minit.yml` is its template; keep it in sync when adding or renaming variables.
- `.ansible/inventory.yml` defines globals such as `minit_os` (`linux` or `macos`) and `minit_config_dir`.
- Roles contribute shell configuration by setting a `<role>_shell_config_blocks` or `<role>_shell_config_lines` fact. The `shell` role merges every variable matching those patterns, so it must come last in `_roles`.
- OS-specific tasks live in `tasks/main-<minit_os>.yml` and are included from the role's `main.yml`.

## Conventions

- Follow `.editorconfig` for formatting.
- Prefix role variables with the role name (`onepass_` for the `1password` role); the global variables above are the exceptions.
- Declare a role's inputs in `meta/main.yml` argument specs, defaults in `defaults/main.yml`, and derived values in `vars/main.yml`.
- Tasks must be idempotent. For commands that cannot report change themselves, check first and set `changed_when`.
- Never commit `minit.yml` or anything else containing personal identifiers. Secrets are referenced by 1Password item UUID and resolved at apply time.
- Commit messages follow [Conventional Commits](https://www.conventionalcommits.org/) with a capitalized subject, e.g. `fix: Guard GCR masking on hosts without the unit`.
