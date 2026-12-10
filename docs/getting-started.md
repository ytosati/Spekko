# Getting started

Full walkthroughs for different kinds of project are in
[Examples](examples.md).

## What you need

- Claude Code with the Spekko plugin installed (see the README).
- A Git repository with a clean working tree. On a new project, an empty
  repository is enough, and `/spekko:init` can create it.
- A GitHub account (or another Git host) is optional. Without a remote,
  Spekko works locally: instead of a pull request, it gives you the two
  commands that keep a finished slice, ready to copy. Connect a remote
  whenever you like.

## Tutorial mode

New to Spekko? Turn on the tutorial when `/spekko:init` offers it, or set
`tutorial: true` in `spekko/config.local.yaml`. Every skill then says where
you are in the loop, explains the terms the first time they appear, and ends
with what happened, which files to look at, and the next command. It changes
nothing in what the skills do, and it is personal: each person turns it on
for themselves. After your first slice is closed, Spekko offers to turn it
off. Details: [`reference/tutorial.md`](../reference/tutorial.md).

## Simplified or complete

The first question of `/spekko:init` is the version
([`reference/experience.md`](../reference/experience.md)):

- **complete**: every option explained and asked, and the full detail while
  working (code, file names, rule IDs, Git);
- **simplified**: a setup of one or two questions, and a conversation about
  what the product does: everyday words, no code unless you keep it, every
  command ready to copy, and, when the next step is yours, what to click or
  type. Spekko still plans, tests, shows a demo and keeps every version in
  Git.

The simplified version can keep parts of the complete one: `git` (branches,
commits and pull requests, explained), `code`, and `advanced` (the setup
questions on preset, critical areas, packs, CI and control). The choice is
personal and can be changed at any time.

## Greenfield: a new project

1. **Set up.** Run `/spekko:init`. It proposes a preset (`personal`, `product`
   or `commercial`) and the packs it detected, explaining each option in
   plain words before it asks, then asks what it could not detect (critical
   areas, the product goal) and whether to turn on the tutorial. It writes
   `spekko/`, the `CLAUDE.md` block, the permissions and, depending on the
   preset, a CI workflow, and commits them on `chore/setup-spekko`.
2. **Merge the setup** pull request (without a remote, run the two commands
   it gives you). In an empty folder, the init first makes an empty commit so
   the main branch exists. `git status` must show nothing to commit:
   `/spekko:shape` starts only from a clean tree.
3. **First slice: the walking skeleton.** Run `/spekko:shape`. The first slice
   is the thinnest end-to-end path through the real stack (for example: one
   screen calls one endpoint that reads one table), with the test command and
   CI running. Approve the shape (G1).
4. **Build and prove.** Run `/spekko:build`. The agent builds, commits and
   pushes each task on the slice branch, reviews the slice, starts the system,
   walks the demo and hands you a demo guide.
5. **Accept or adjust (G2).** Follow the guide. Send notes with
   `/spekko:adjust <notes>`, or accept.
6. **Close.** Run `/spekko:close`: specs are reconciled with what was built,
   the roadmap is updated, the pull request is opened, and the next slice is
   proposed. Merge the pull request, then `/spekko:shape` again.

From the second slice on, the specs grow only with what each slice needs.

## Brownfield: an existing code base

1. **Set up.** Run `/spekko:init`. It detects the stack, the commands and the
   folders, and moves existing project rules into the constitution with your
   agreement.
2. **Map.** Run `/spekko:map`. It writes `spekko/context.md` (the system as it
   is, with verified commands and hotspots) and lists the capabilities in
   `spekko/product.md`. No detailed spec is written yet.
3. **First change as a slice.** Run `/spekko:shape <the change>`. Before
   shaping, the agent writes a short as-is spec of only the area the change
   touches (rules marked `[AS-IS]`). In critical areas, characterization tests
   pin down today's behavior before it changes.
4. Continue with build, adjust and close as in a greenfield project.

Small fixes do not need a slice: `/spekko:quick <the fix>` checks the spec,
adds a failing test, fixes, commits on its own branch and opens a pull
request.

## Daily use

| You want to | Run |
|---|---|
| know where things stand | `/spekko:status` |
| plan the next increment | `/spekko:shape` |
| more control on this run | add `--guided` to any skill |
| let the agent run a whole slice | `/spekko:shape --auto` |
| let the agent run the milestone, asking only business questions | `/spekko:shape --pilot` |
| fix something small | `/spekko:quick <what>` |
| change a rule across capabilities | `/spekko:spec <the change>` |
| understand a change | `/spekko:explain S4` |
| check coverage | `/spekko:trace` |
| check for leaked secrets | `/spekko:sweep` |
| check the spec structure (IDs, citations) | `bash spekko/bin/spekko-lint.sh` |
| bring a project up to a new Spekko version | `/spekko:init upgrade` |

## Calling it by name

In a project with Spekko, the main agent of the session is called **Spekko**
(the `CLAUDE.md` block says so), so you can write "Spekko, what is next?".
When a request matches a command, it runs it or names it. Projects set up
before this can ask `/spekko:init` to rewrite the `CLAUDE.md` block.

## Milestones and slice size

- **Milestones** are optional. When several slices serve one goal ("cards
  with art"), add a line under "Milestones" in `spekko/roadmap.md` with an
  exit criterion a person can check, and mark it active. Each slice of it
  carries `(M2)`; `/spekko:status` shows the progress, and the slice that
  meets the exit closes with a milestone demo and a short retrospective. A new
  project starts with `M1`, the first version a person can use.
- **Slice size** is counted in reviewable lines: lockfiles, snapshots and
  generated code (`limits.size_exclude`) do not count. When a slice cannot be
  smaller without losing its demo, such as the walking skeleton, the shape
  gives it its own `Budget:` and asks you at G1. The build never splits a task
  or a file; past the budget, it asks before moving the remaining lanes to the
  next slice.

## Coming from a monolithic spec

Projects that already keep one large spec, plan and task list can move
gradually:

1. Run `/spekko:init` and keep the existing files.
2. Run `/spekko:spec split <file>`: rules move into one spec per capability
   with new prefixes, and a mapping from old to new IDs is recorded in
   `spekko/decisions.md`. Tests that cite old IDs keep working until they are
   next touched; `/spekko:trace` reports them.
3. Open work in the old task list becomes the roadmap: each milestone or
   phase becomes a roadmap milestone, the current one active with its open
   tasks as slice items in "Next", and the rest one line each.
