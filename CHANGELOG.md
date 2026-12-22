# Changelog

All notable changes to Spekko. The format follows Keep a Changelog and the
version follows Semantic Versioning.

## [Unreleased]

The slice loop, with a command per step and the same ceremony for every change,
gives way to one entry sized by risk. `/spekko:init upgrade` converts a project
and deletes nothing.

### Added

- `/spekko:do`: the one way in, typed or in plain words. It sizes each request
  as small, medium or critical by what a mistake would cost, and follows that
  path: small is built and saved; medium adds a plan of up to 15 lines, one
  review and a demo; critical adds written rules and tests before the code. It
  also adjusts, resumes and undoes.
- Two modes, `result` and `code`, chosen per person (`mode` in the config). They
  change how Spekko speaks, what it asks and who merges.
- `/spekko:init` recognizes a project that already has its own method. When
  Spekko takes over the workflow, it first shows what it understood of the
  product, and keeps its goal, spec, code standards and rules.
- With the demo, Spekko says how the work was done: the size, the agents called
  or not, and why. After the setup and after each delivery that is saved, it
  suggests `/clear` and says how to go on. Before that, it offers to keep in
  `CLAUDE.local.md` what the person said about how they like to work.
- `/spekko:init` and `/spekko:status` check whether the guard hook is active and
  say so when it is not, as in organizations that only allow their own hooks.
- Questions, approvals and acceptances come as interactive cards when the app has
  them.
- `commands.test_full` and `limits.fast_gate_minutes`: `/spekko:map` measures the
  tests and separates the whole suite when it is slow.
- The map of an existing project lists what already failed before Spekko, and adds
  each fix to the deliveries.
- `existing_spec`: `spekko-lint` lists the rules of a spec from before Spekko that
  no test or manual check cites.
- `spekko-lint` warns about active rules and criteria that no test or evaluation
  cites.
- The guard hook blocks merging a pull request in `code` mode, and pulling
  another branch into the main one. In `result` mode it allows merging one
  branch or pull request, in one exact form. Protected paths accept names with
  `*`, and the ones in `spekko/config.local.yaml` count.

### Changed

- The review is one deep pass per delivery. The `reviewer` agent reads the code
  and the decisions behind it, also the ones nobody recorded, confirms each
  finding, and hands over a verdict, at most three decisions to answer, at most
  three places worth reading, and what was not checked. The rules are in
  `reference/review.md`.
- The state of the work is in Git: the first commit of a branch is its plan, and
  a merge is a delivery. `spekko/product.md` has one list of deliveries.
- Specs hold only the rules of critical areas; other behavior is described by
  its tests.
- `/spekko:init` asks at most three questions and reports the defaults it chose.
- `spekko/context.md` is a one-page map.
- Each commit runs the tests of what changed. The whole suite passes before the
  main branch is reached: in the CI when it runs there, otherwise here.
- A gate result is reused when nothing it covers changed since.
- The guard hook starts no process in the common case.

### Removed

- `/spekko:shape`, `build`, `adjust`, `close`, `quick`, `commit`, `spec`,
  `trace`, `explain` and `sweep`. `/spekko:do`, `spekko-lint` and plain
  questions cover them.
- Presets, profiles, control levels, Git autonomy, the simplified and complete
  experiences and the tutorial.
- The slice and roadmap files, and the `architect`, `spec-reviewer` and
  `docs-writer` agents.

### Fixed

- The guard hook covers every Spekko project a call reaches. It follows the
  command through `cd`, `git -C`, subshells and their PowerShell forms, checks
  each Git command against the branch of the project it runs in, and reads the
  paths the command names. It was off, without a warning, when the session was
  opened in another folder, and it blocked work in a worktree while the main
  checkout was on the main branch.
- `/spekko:init` lists every `ask` permission that would stop a step, keeps an
  existing decision log, and, when it may not change a file or remove one, leaves
  it ready with commands that work in any terminal, in a safe order.
- `/spekko:init` run from a local copy of the plugin no longer turns on the
  published version in the project, and marks `spekko_version` with
  `+unreleased`. `/spekko:init upgrade` then lists only what is missing.
- The agent can run every Spekko skill except `/spekko:init` when the request
  matches it. They were reserved for typed commands.
- The guard hook blocks forms it let through: a push to the main branch by its
  full ref, between quotes or followed by another command; `git push --all` and
  `--mirror`; switching to the main branch and writing to it in one command; a
  force-push in joined flags; and a protected path after `<` or `@`, or on a
  line of its own. It reads lists written without indentation.
- The guard hook no longer blocks a commit or a pull request because its text
  names a protected path or a blocked command.

## [0.2.1] - 2026-12-10

### Added

- `spekko_version` in `spekko/config.yaml`: the plugin version that set up
  or last upgraded the project. `/spekko:init upgrade` reads it to list the
  changes since, and updates it.

### Fixed

- `/spekko:init` writes its commit messages in `language.artifacts`; the
  empty first commit of a repository with no commits is made after the
  interview, once that language is known.

## [0.2.0] - 2026-12-10

### Added

- Packs: optional modules enabled under `packs:`; each adds steps and checks
  only when listed.
- `ai` pack: metric acceptance criteria
  (`metric <name> <op> <threshold> on eval "<dataset id>"`), a slow evaluation
  gate (`commands.eval`, at Prove and Close only, with `limits.eval_rounds`
  and the `paid-eval` and `tracked-artifact` kinds of `control.ask_on`),
  `demo.kind: model`, evaluation results kept in the slice file, and tracked
  datasets and prompts.
- `init` detects machine learning and LLM projects and proposes the `ai` pack.
- `security`, `data` and `delivery` packs: threats as acceptance criteria and
  audits; migrations, expand and contract and upgrade tests; container and CI
  rules, build and smoke tests, rollback notes.
- Presets for `init`: `personal`, `product` and `commercial`. `personal` is
  the lightest (`lite`, `recommended`).
- Two experiences, chosen first in `init` and kept per person in
  `config.local.yaml`: `complete`, and `simplified`, a setup of one or two
  questions and a conversation in everyday words with no code and Git done
  quietly. A simplified experience can keep `git`, `code` or `advanced` in
  full. The method is the same in both.
- Local mode: without a remote, Spekko commits locally, skips pushes and pull
  requests, and hands over a finished slice with the two merge commands ready
  to copy. `init` creates the repository and sets the commit name and email
  when missing.
- `prove.explain`: the demo guide explains how each slice works.
- Slow gate commands `e2e`, `audit`, `build` and `smoke`, fast gate command
  `migrations`, and the `destructive-migration` and `deploy` kinds of
  `control.ask_on`.
- A CI workflow template with the fast and slow gates.
- `spekko-lint`: a deterministic check of spec IDs, their citations, metric
  criteria and open decisions; `init` copies it into each project and
  `init upgrade` refreshes it.
- Slice files: the spec delta grouped as ADDED, MODIFIED and REMOVED, a
  constitution check with justified exceptions, and a consistency check at the
  end of the shape.
- Slice status `done`, set only after the merge: the agent finishes a slice as
  `closed`.
- A size budget per slice, in reviewable lines (`limits.slice_max_changed_lines`;
  `limits.size_exclude` leaves out lockfiles, snapshots and generated code).
  A slice that cannot be smaller without losing its demo declares a `Budget:`
  at the shape, approved at G1. Past the budget, the build asks before moving
  the remaining lanes to the next slice; at `auto` it goes on and records the
  overrun. It never splits a task or a file.
- The method's related work: what Spekko takes from OpenSpec, GitHub Spec Kit,
  the BMad Method and GAAI.
- A clearer `init`: a short orientation, then every option explained in plain
  words, with when to choose it, before the question; "Choosing" tables in
  the presets, profiles, control and git references; a "custom" preset that
  asks the three settings one by one.
- Tutorial mode (`tutorial: true` in `spekko/config.local.yaml`, offered by
  `init`): every skill says where the maintainer is in the loop, explains the
  terms, and ends with what happened, what to look at and the next command.
- Milestones (optional): a roadmap section that groups slices toward one goal
  with an exit criterion. One is active at a time; `status` shows its
  progress, and the slice that meets the exit closes with a milestone demo, a
  short retrospective and a suggested release tag. A new project starts with
  `M1`. `spekko-lint` 0.3.0 reports a slice that names a milestone the
  roadmap does not list.
- The main agent is called Spekko in the `CLAUDE.md` block, so the
  maintainer can address it by name. Existing projects get it by asking
  `init` to rewrite the block.

- Milestone route: the active milestone lists, in order and provisionally,
  the slices that lead to its exit (what a person can do after each, and the
  command that shapes it). `/spekko:init` drafts the route of `M1`,
  `/spekko:shape` with no idea takes its first open item, `/spekko:close`
  ticks it and revises the rest, and `/spekko:status` shows it.

### Fixed

- `skills/build/` was missing from the repository: the Python `.gitignore`
  template ignored every `build/` folder. CI now checks that every skill the
  README names is committed.
- The `reviewer` agent's description named `/spekko:close` as a caller;
  only `/spekko:build` runs it.
- `/spekko:init` in a repository with no commits: it makes an empty first
  commit on the main branch before writing anything, so the setup has a main
  branch to merge into; the local hand-off creates the main branch when it
  still has no commit (`git branch main <branch>`).
- `/spekko:init` copies `spekko-lint.sh` with LF line endings and adds
  `*.sh text eol=lf` to `.gitattributes`, so the script runs on Windows with
  `core.autocrlf=true`.
- `/spekko:init` writes `enabledPlugins` and the marketplace, with
  `autoUpdate`, into `.claude/settings.json` instead of asking for
  `claude plugin install --scope project` after the commit, which left the
  tree dirty and blocked `/spekko:shape`. The README explains how to update
  the plugin.
- `/spekko:shape` stops when the setup is not merged into the main branch yet.
- The `areas` format (name, `paths`, `agent`) is shown as a commented example
  in the config template and in the customization guide.
- The init tour says how to start: merge the setup, keep the tree clean, and
  shape the first item of "Next"; tasks are written by `/spekko:shape`.

### Changed

- Gates split into a fast gate (before every commit) and a slow gate (at Prove
  and Close).
- The guard hook allows a single hash-only command and an exact
  `commands.eval` entry to name a protected path.
- The guard hook starts no extra process on the common path: about 0.1 s per
  tool call on Windows instead of more than 1 s.
- The README is rewritten for first-time readers, with the logo, a quick
  start, and the reference material folded into collapsible sections.

### Documentation

- `docs/examples.md` and `docs/pt-BR/exemplos.md`: a quick start and
  walkthroughs of greenfield and brownfield projects, from a study project
  with RAG to commercial software and legacy code.

## [0.1.0] - 2026-12-10

### Added

- The slice loop: `/spekko:shape`, `/spekko:build`, `/spekko:adjust`,
  `/spekko:close`, with two human gates (shape and demo).
- Project setup and brownfield mapping: `/spekko:init`, `/spekko:map`.
- Fast lane and supporting skills: `/spekko:quick`, `/spekko:spec`,
  `/spekko:status`, `/spekko:trace`, `/spekko:explain`, `/spekko:sweep`,
  `/spekko:commit`.
- Agents: `implementer`, `qa`, `reviewer`, `spec-reviewer`, `architect`,
  `mapper`, `docs-writer`.
- Three independent settings: profile (`lite`, `standard`, `strict`), control
  level (`guided`, `recommended`, `auto`, also per run by flag) and Git
  autonomy (`push`, `commit`, `ask`).
- Guard hook: blocks the main branch, force-pushes, destructive commands and
  protected paths; tested on Linux, macOS and Windows.
- Templates for the project files, and the method and guides in English and
  Portuguese.
