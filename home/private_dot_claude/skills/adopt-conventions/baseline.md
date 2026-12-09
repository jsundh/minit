# Baseline

Rules to draw from when writing a repository's agent rules. Each one is stated without a
toolchain; restate it in the target repository's terms.

Some rules live in the user's global rule files under `~/.claude/rules/` and are only pointed to
here. Read those files and restate what fits, because other agents and readers see only the
checked-in text.

## Documentation

Documentation records what a reader needs to act safely and cannot recover quickly from the
source of truth.

Write it as concise technical guidance for the future maintainer or operator. Every sentence
changes a decision or an action that reader will take.

### Ownership

- State each fact once, under the narrowest durable owner, and link to it from elsewhere.
- The agent rules hold what an agent needs before it can find more specific guidance:
  validation commands, constraints behind the layout, and the rules for changing the repository.
- The README holds what a person needs to set up and use the project.
- A larger repository adds a `docs/` directory for cross-cutting contracts and a page that maps
  each subject to its owning document.
- Schemas, configuration, command help, tests and code own exact interfaces and defaults.
- A comment owns a constraint on the code beside it.
- A commit message owns the rationale and history of a change.
- Read the owner before changing its subject. One existing example does not define the contract,
  and an existing deviation is not precedent for a new one.

### Content

Keep:

- contracts and policy that apply across several implementations;
- the reason behind a non-obvious decision, compressed to the constraint or tradeoff that forces
  it;
- hazards, failure boundaries and recovery decisions;
- manual or external state the repository cannot declare;
- ordered procedures where checkpoints or continuation points matter;
- short examples that expose a repository-specific trap.

Leave out:

- what a file plainly shows: field lists, defaults, inventories, file trees, generated output;
- a step-by-step retelling of an implementation;
- upstream installation or operating instructions;
- incident narrative, work history and discovery narrative.

Verify every technical and operational claim against the implementation. Delete an unsupported
claim instead of polishing it.

Use a concrete value when it carries the explanation.

### Exceptions and history

- Describe current behavior in the present tense.
- Beside a version pin, workaround or other exception, state why it is needed and what makes it
  removable. Delete the note when the exception ends.
- Former layouts, finished migrations and abandoned approaches belong in commit messages.
- An unimplemented design belongs in a plan or an issue.

### Prose

The sentence-level rules live in `~/.claude/rules/writing.md`. These apply to documents:

- Write warnings as imperatives.
- Use a table only for a mapping or comparison.
- Keep links to repository files relative and descriptive.
- Leave out empty headings, placeholder text, rhetorical transitions and closing summaries.
- Shorten a document that narrates its implementation. Never drop a recovery boundary to make one
  shorter.

### Change review

- A functional change includes a pass over every document it can make stale: values, names,
  paths, commands, interfaces. Search all owners instead of updating the nearest file.
- Drift found on the way is a defect. Fix it in the same change.
- After materially adding or restructuring documentation, have a reviewer that did not write it
  compare the claims with the implementation and report without editing. Automated link checks
  cannot establish that a claim is true.

### Runbooks and diagrams

Add these when the repository has operator procedures or a topology worth drawing.

- A runbook holds the repository-specific parts of an operation: scope, impact and prerequisites,
  where the commands run, the ordered commands, a stop/go check before each irreversible step,
  success criteria, and where to resume after a failure.
- A runbook names the source of a changing input, such as a version, instead of embedding its
  current value. Prefer a helper command when it makes a repeated sequence safer.
- Draw a diagram when the reader would otherwise reconstruct several relationships or branches
  in their head. Keep every rule and warning in prose too, so the document works without it.
- Update a diagram in the same change that makes a node, edge or label stale.

## Code

The code rules live in `~/.claude/rules/code-design.md`, `naming.md` and `comment-discipline.md`,
with `python.md` for Python. Restate a rule where the repository gives it concrete nouns: which
constructs count as a shallow wrapper here, what an early exit looks like in its scripts.

- Never edit a generated file. Change its source and run the generator.

## Commits

The commit, history and push rules live in `~/.claude/rules/git.md`. Restate them with the
repository's own terms: its subject prefix scheme, which branches may be force-pushed, and how a
branch lands.

- A commit takes the prefix of what it is about; documentation or configuration that rides along
  keeps the functional prefix.
- Name what was not verified in terms of the repository: a host, platform or path the change was
  not run on.
- Commit a verified change without waiting to be asked, so changes do not pile up in the working
  tree.
- State what a push sets in motion when it deploys something.
- Never commit personal identifiers or secrets.

## Plans

- A plan is temporary working state in one fixed untracked file. Write one when asked or when
  planning must survive a session.
- Never commit a plan.

## Issues

Add these when the repository tracks work in issues.

- Capture durable follow-up work in an issue. Check for an existing issue first, and update or
  close affected issues as work advances.
- Reference an issue from a commit with a plain `Refs #<n>` line. Closing an issue is a
  deliberate step, never a side effect of a commit.
- Keep issue numbers out of code and documentation, except in a TODO that says when the adjacent
  workaround can go.

## Operating rules

Add these when the repository can change something outside its own working tree.

- Read-only operations, dry runs and diffs need no approval.
- Ask before an operation that changes live state, unless the request or an earlier go-ahead for
  the task covers it. Name the commands in question in the agent rules.
- A go-ahead also covers the recovery steps needed when an approved step fails partway.
- Changing something that serves nothing yet, such as a service being set up for the first time,
  needs no approval.
- Never rerun a slow or state-changing command only to see why it failed. Read its log or its
  captured output.
- Announce a disruptive step immediately before running it: what happens, its impact, and why the
  go-ahead covers it.
- Hand interactive authentication to the user.
- Publish nothing outside the user's own repositories without approval.
