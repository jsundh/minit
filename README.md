# minit

My minimal environment init: the per-user environment (`$HOME`) of my
[Fedora Atomic](https://fedoraproject.org/atomic-desktops/) machines, managed with
[chezmoi](https://www.chezmoi.io/). The OS images themselves come from
[my-bluefin](https://github.com/jsundh/my-bluefin).

| Image      | Desktop    |
| ---------- | ---------- |
| Bluefin DX | GNOME      |
| Bazzite DX | KDE Plasma |

It manages dotfiles (fish, git, ssh, tmux), Homebrew packages, the 1Password SSH
agent, Git commit signing, etc.

## Set up a new machine

Requirements, all provided by the image: Homebrew in `/home/linuxbrew/.linuxbrew`,
1Password with the `op` CLI, `cifs-utils` for the SMB mounts, and `sudo` rights. The
1Password account must hold the items listed in
[`1password.yml`](home/.chezmoidata/1password.yml), which hold the values that
are never committed, such as the Git identity.

1. Sign in to the 1Password desktop app and turn on
   [CLI integration](https://developer.1password.com/docs/cli/get-started#step-2-turn-on-the-1password-desktop-app-integration)
   and the SSH agent.
2. Install chezmoi, clone the repo and initialize:

   ```sh
   brew install chezmoi
   git clone https://github.com/jsundh/minit.git ~/src/minit
   chezmoi init --source ~/src/minit
   ```

3. Review and apply:

   ```sh
   chezmoi diff
   chezmoi apply
   ```

   The first apply also runs the setup scripts, which ask for the `sudo` password if
   the login shell has to change and to set up the [SMB mounts](#change-the-smb-shares).
   1Password asks to approve reading the SSH public keys, the Git identity and the NAS login.

## Updates

A systemd user timer, `minit-update.timer`, pulls the repo and applies it daily and
five minutes after login. A failed run shows a desktop notification. A run fails while
a target in `$HOME` differs from what chezmoi last wrote; `chezmoi apply` asks whether
to overwrite it.

```sh
systemctl --user start minit-update            # run now
journalctl --user --identifier minit-update   # log
```

A run does nothing while `home/` has uncommitted changes, and it only fast-forwards
to a commit signed by a key in `~/.ssh/allowed_signers`. It skips the templates that
read 1Password (`~/.gitconfig`, `~/.ssh/allowed_signers` and the SMB mounts), because
each read needs approval. When an update changes one of them, a notification asks to run
`chezmoi apply`. After changing one of their items in 1Password, run it without waiting
for one.

### Dependency updates

Renovate runs in homelab's Concourse `renovate` pipeline, which lists this
repository in `RENOVATE_REPOSITORIES` and uses a fine-grained GitHub token with access
to it. It tracks the pinned dependencies: fish plugins, pre-commit hooks and CI tools
([`renovate.json`](renovate.json)). It waits until a release is seven days old, except
fish plugin commits, which carry no release date. Pending updates appear in the
Dependency Dashboard issue; tick one there, and the next run opens its pull request.

Land the pull requests with the `/land-renovate` skill in Claude Code, which reviews
each update and cherry-picks it onto local `main` with your signature; then push
`main`. Never merge one on GitHub: Renovate's commits are unsigned, GitHub signs a merge
with its own key, and every host stops updating while such a commit is the tip of `main`. To recover, push a
commit signed by you on top.

## Repository layout

`home/` is the chezmoi source state; the root holds only documentation and tooling.
Inside `home/`, each file maps to its target in `$HOME` by chezmoi's
[source state attributes](https://www.chezmoi.io/reference/source-state-attributes/),
so `home/dot_config/` becomes `~/.config/`. The directories starting with `.chezmoi`
hold configuration instead of targets. The parts most changes touch:

- [`home/dot_homebrew/Brewfile`](home/dot_homebrew/Brewfile): Homebrew formulae, taps and uv tools.
- [`home/.chezmoiscripts/linux/`](home/.chezmoiscripts/linux/): setup scripts that run
  after the files are written, with one subdirectory per desktop.

[AGENTS.md](AGENTS.md#architecture) describes each part and the constraints behind it.

## Common changes

### Add a tool

Add a `brew "<formula>"` (or `uv "<tool>"`) line to `home/dot_homebrew/Brewfile`, then
`chezmoi apply`. Shell configuration for it goes into a new file in
`home/dot_config/private_fish/conf.d/`. fish runs `conf.d` files (its own, the
image's and fisher's, sorted by name) before `config.fish`, and `config.fish` puts
Homebrew on `PATH`, so call Homebrew binaries in `conf.d` by absolute path.

Aliases go in `home/dot_config/private_fish/config.fish`, so they are defined only
after every `conf.d` snippet has run.

For a fish plugin, add it to `home/dot_config/private_fish/fish_plugins` as
`<owner>/<repo>@<commit>`, pinned to the full SHA of the latest commit on its default branch.

### Add a host-specific setting

Base it on something the template can detect, such as an installed program
(`lookPath`), a file (`stat`) or `.chezmoi.osRelease`. To skip a whole file on some
hosts, add a condition to `home/.chezmoiignore`.

### Add a desktop-specific file or script

Scripts go into `home/.chezmoiscripts/linux/gnome/` or `.../kde/`; `.chezmoiignore`
skips the directory of a desktop that is not installed. Files that live in `$HOME` go
in their normal place in `home/` and are skipped on other desktops in
`home/.chezmoiignore`, for example:

```
{{- if not (lookPath "plasmashell") }}
.config/kwinrc
{{- end }}
```

### Change the file manager bookmarks

Edit the two lists of directories under `~` in
[`home/.chezmoidata/bookmarks.yml`](home/.chezmoidata/bookmarks.yml). On each
`chezmoi apply`, Files and Dolphin show the `shown` directories after the XDG folders
(Documents, Downloads and so on), in list order, and drop the `removed` ones; the
directories themselves stay. Bookmarks added in the sidebar stay too. To drop a `shown`
directory, move it to `removed`: deleting the entry leaves its bookmark in place.

### Change the SMB shares

The SMB mounts come from the 1Password Login item `onepassword.nas` in
[`home/.chezmoidata/1password.yml`](home/.chezmoidata/1password.yml):

- its username and password;
- a website labeled `server`: the NAS hostname, with or without `smb://`;
- one field per share in a section named `shares`. The label names the directory
  under `~`, the value the share on the NAS. Both may contain only letters, digits,
  `.`, `_` and `-`.

After editing the item, run `chezmoi apply`. It writes the login to
`/etc/cifs/nas.cred` and the shares to a marked block in `/etc/fstab`, keeping the
previous file as `/etc/fstab.bak`. Each share mounts on first access to `~/<label>`
and unmounts after 10 minutes unused. systemd gives up a mount after 15 seconds while
the NAS is unreachable. The script stops instead of mounting over a
directory that is not empty.

## Development

```sh
uvx pre-commit run --all-files   # YAML, whitespace, shellcheck, links, rendering
```

The `Check` workflow in [`.github/workflows/`](.github/workflows/) runs the same hooks
on every pull request and push to `main`.
