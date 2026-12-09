---
name: land-renovate
description: Review and land open Renovate pull requests on local main with the user's signature, so hosts that only fast-forward to signed commits accept them. Use when asked to land, merge, review or process Renovate PRs or dependency updates in this repository.
---

# Land Renovate pull requests

Every host fast-forwards to `origin/main` with `git merge --ff-only --verify-signatures`
(`minit-update`), which requires the tip to be signed by a key in
`~/.ssh/allowed_signers`. Renovate's commits are unsigned and GitHub's merge buttons
sign with GitHub's key, so a host stops updating while such a commit is the tip. A
Renovate pull request therefore lands by cherry-picking its commit onto local `main`,
where it is signed with the user's key.

Never merge, approve or close a pull request on GitHub, and never push `main`: the user
pushes. Renovate closes its pull request by itself once `main` contains the update.

The working tree may hold other sessions' uncommitted work: never stash, reset or
discard it, and never switch branches.

## 1. List the pull requests

```sh
git fetch origin
git status --short --branch
gh pr list --state open --json number,title,headRefName,headRefOid,isDraft,mergeable \
    --jq '.[] | select(.headRefName | startswith("renovate/"))'
```

Renovate runs in homelab's Concourse pipeline with the user's token, so its pull
requests and the Dependency Dashboard issue are opened in the user's name.

Stop when HEAD is not `main` or `main` is behind `origin/main`, and report it. Ignore
the Dependency Dashboard issue. Take the pull requests the user named, or all of them,
oldest first, and take each through steps 2 to 5 before starting the next.

## 2. Check that it is ready

Renovate force-pushes its branches, so fix the commit under review once:

```sh
sha="$(git rev-parse origin/<headRefName>)"
gh pr checks <number>
git log --format='%h %an <%ae> %s' "origin/main..$sha"
```

Stop and report for that pull request when:

- `$sha` differs from the pull request's `headRefOid`: fetch again and restart step 2,
- a check fails or is still pending,
- the range holds more than one commit, or a commit by another author than the
  pipeline's `RENOVATE_GIT_AUTHOR`,
- `mergeable` is `CONFLICTING`: tell the user to tick the rebase checkbox in the pull
  request description, so Renovate rebases it.

## 3. Review the update

Read `git show "$sha"` and the release notes in the pull request description
(`gh pr view <number>`). Pinning exists so that no upstream change reaches a host
unreviewed, so look at what each update pulls in:

- **fish plugins** (`home/dot_config/private_fish/fish_plugins`): commit digests on the
  default branch, with no release notes. List the upstream commits and read their diff:

  ```sh
  gh api repos/<owner>/<repo>/compare/<old>...<new> \
      --jq '.commits[] | .sha[:7] + " " + (.commit.message | split("\n")[0])'
  gh api -H 'Accept: application/vnd.github.diff' repos/<owner>/<repo>/compare/<old>...<new>
  ```

  fish runs the plugin's `conf.d` files in every shell, and fisher itself runs during
  `chezmoi apply`.
- **pre-commit hooks and CI actions** run on the user's machine and in CI. Read the
  release notes for changed behavior and new defaults.
- **chezmoi, uv or pre-commit in the workflow**: a major version can change flags that
  `tools/check-render.sh` or the workflow use.

Report a short summary per update: what changed, and anything that runs new code at
shell startup, downloads, evaluates remote input or touches credentials. When a change
looks suspicious or unclear, stop and ask the user before landing it.

## 4. Land it

```sh
git cherry-pick --no-commit "$sha"
git commit -c "$sha"
```

`-c` keeps Renovate as author and opens its message for rewording; write the message
with `-F` instead of an editor when there is none:

- subject: `chore: Update <what>` with a capital first word, as Renovate writes it;
- body: why the update is taken (from the review in step 3) and what was not verified,
  such as a desktop it was not applied on.

The commit is signed once; 1Password asks the user to approve it. When the cherry-pick
conflicts, run `git cherry-pick --abort`; when it refuses to start because of local
changes, nothing was picked. Report either case. Then verify the signature the hosts
check:

```sh
git verify-commit HEAD
```

## 5. Verify

```sh
uvx pre-commit run --all-files
chezmoi diff --skip-secrets
```

For an update that changes `home/`, a real `chezmoi apply` is the final check (ask
first unless the request covers it, see [AGENTS.md](../../../AGENTS.md#usage-and-validation)).
For fish plugins, then check `fish -c 'fisher list'` and start a new shell.

When verification fails, stop before the next pull request, leave the commit unpushed
and report what failed. Let the user decide whether to drop it with
`git reset --keep HEAD~1`, which keeps other uncommitted work.

## 6. Hand over

Tell the user which commits are ready on `main` and that pushing is theirs. List the
pull requests that were skipped, with the reason for each.
