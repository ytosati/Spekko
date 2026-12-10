# The Spekko method

Spekko is spec-driven development without the waterfall. The specification is
the source of truth, but it is never "finished" before code starts: it grows one
vertical slice at a time, and every slice feeds what it learned back into it.

This document explains the method and the reasons behind it. The rules the
skills follow live in [`reference/`](../reference/).

## Principles

1. **The spec is the contract, not a phase.** Behavior is written down before it
   is built, but only the behavior the next slice needs. Nothing is specified
   "for later" in detail.
2. **Every slice ends in working software.** A slice is a vertical increment that
   crosses every layer it needs and ends with a demo in the running system.
3. **Reliability comes from automatic gates, not from approvals.** Tests, type
   checks, a guard hook, an automatic review and CI stop defects. People are
   asked only for what needs judgment.
4. **Two human gates per slice, by default.** The maintainer approves the
   *shape* of a slice and accepts its *demo*. Everything between runs without
   stopping. The control level moves this up (more questions) or down (fully
   automatic), per project, per person or per run.
5. **Decide, log, continue.** An ambiguity that is not a rule of the constitution
   is resolved by the simplest reading, recorded in the slice file, and shown at
   the demo. The agent stops only for what it must not decide alone.
6. **Spec what you touch.** In an existing code base, behavior is specified area
   by area, when a slice first changes it. There is no "document everything"
   phase.
7. **Write once.** A rule lives in one place (its capability spec). Tests cite
   its ID; traceability is derived from those citations, never kept by hand in
   a second table.
8. **Small and short-lived.** Slices are small, branches live for days, not
   weeks, and an adjustment that grows becomes the next slice.

## Why it is not a cascade

A cascade (waterfall) runs each phase over the whole product: all requirements,
then all design, then all code, then all tests. Feedback arrives at the end,
when change is most expensive.

Spekko runs every activity inside every slice, over a small part of the product:

```
          Shape ──G1──▶ Build ──▶ Prove ──G2──▶ Close
            ▲                                     │
            └──────── learnings, spec, roadmap ◀──┘
```

Planning uses three horizons (rolling wave):

| Horizon | Detail | Where |
|---|---|---|
| Now | the current slice: spec delta, tasks, demo | `spekko/slices/<id>.md` |
| Next | one or two slices: goal and demo in one or two lines | `spekko/roadmap.md` |
| Later | a list of ideas, one line each, freely reordered | `spekko/roadmap.md` |

Above the horizons, optional **milestones** group the slices that reach one
goal. Each has an exit criterion a person can check end to end, written like
a demo, and one is active at a time: its slices fill Now and Next, and later
milestones stay one line. The active milestone carries a **route**: the
ordered, provisional list of slices that lead to its exit, one line each
(what a person can do when the slice is done, and the command that shapes
it). It is the guide for what to ask next: Next is its first one or two open
items, `/spekko:shape` with no idea takes the first, and each close revises
the rest with what was learned. A route has no tasks: tasks are written at
shape, for one slice at a time. `/spekko:status` shows the active milestone's
progress. When the slice that meets the exit criterion closes, the close adds
a milestone demo and a short retrospective, and suggests a release tag. A
milestone is a goal with an exit, not a tree of epics and stories.

Architecture is decided the same way: the decisions that are expensive to
change later (data model, stored formats, public contracts, protocols) are made
in the first slice that exercises them, and recorded in `spekko/decisions.md`.
Everything else is decided when it is needed.

## The slice loop

### Shape (ends at gate G1)

Turn the next roadmap item into a slice file:

- **Goal** in one sentence and **Demo**: the steps a person runs in the system to
  see the capability working.
- **Spec delta**: the rules (R) and acceptance criteria (AC) the slice adds,
  modifies or removes in the capability specs, summarized in those three
  groups. Acceptance criteria are concrete examples (Given / When / Then), or
  metrics on an evaluation set, that become tests or evaluations.
- **Constitution check**: the non-negotiable rules the slice puts at stake and
  how it keeps them; an exception needs a reason and the maintainer.
- A **consistency check** closes the shape: every task covers an ID, every new
  criterion has a task, and the structure passes `spekko-lint`.
- **Tasks**: a short checklist grouped into *lanes*, one per area of the code
  base, so independent lanes can be built in parallel.
- **Risks** and the **expensive decisions** the slice exercises.

The shape is small enough to read in about five minutes. If it has more tasks
than the limit (`limits.slice_max_tasks`), it is split.

**G1:** the maintainer approves the shape, or corrects it. Open `[DECIDE]` items
that block the demo are answered here. (At control level `auto` or `pilot`,
the shape is shown and the build starts.)

### Build

- Lanes whose areas do not overlap run in parallel, each with one implementing
  agent; small lanes are done directly.
- Work in a *critical area* (secrets, accounts, money, ownership, anything the
  constitution names) starts with tests written from the spec.
- Each task ends at the **fast gate**: the configured test, type-check and
  lint commands pass. Then it is committed on the slice branch and the branch
  is pushed (per `git.autonomy`). Failures get at most `limits.fix_rounds`
  attempts; a test is never weakened to pass.
- At the end of the build, one **automatic review** of the slice diff runs.
  Small findings are fixed at once; others are listed for the maintainer.

### Prove (ends at gate G2)

- The **slow gate** runs: checks too slow or too costly for every commit, such
  as model evaluations. A metric below its threshold is a failing gate.
- The system is started and the demo is walked by the agent itself (browser,
  API calls, CLI, or metrics and examples for a model, per `demo.kind`), with
  any extra checks the project configured.
- The maintainer receives a **demo guide**: how to start, numbered steps with
  what to see, what is new, and the decisions the agent took on their behalf.

**G2:** the maintainer accepts the demo or sends notes. Notes are applied as one
batch (`/spekko:adjust`), at most `limits.adjust_rounds` times. Anything beyond
that, or anything that is new scope, becomes an item in the roadmap. (At
control level `auto` or `pilot`, the slice closes and the pull request, or the
local hand-off, carries the demo guide; notes arrive afterwards.)

### Close

- The fast and slow gates run, `spekko-lint` checks the structure (IDs,
  citations, metric criteria, open decisions), traceability is derived from
  the tests and evaluations, and in the strict profile a security sweep runs.
- **Learn:** the specs are reconciled with what was built, decisions are recorded,
  the roadmap is reordered, and the next slice is proposed.
- A pull request is opened (or the merge is proposed) and the slice is
  `closed`. Merging into the main branch is always the maintainer's action,
  and only the merge makes a slice `done`: built is not done.

## Speed without losing reliability

| Bottleneck in heavy spec-driven setups | Spekko's answer |
|---|---|
| Approval of every commit and push | Commits and pushes are automatic on the slice branch; the main branch is blocked by the guard hook; the maintainer reviews the slice as a whole. |
| One huge spec, plan and task list | One spec per capability with a size budget; tasks live inside the slice file; agents read only what a slice cites. |
| The same rule repeated in spec, plan, tasks and a coverage table | A rule has one home; tests cite its ID; `/spekko:trace` derives coverage. |
| Tasks written in full detail months ahead | Only the current slice is detailed; the next ones are one line. |
| Work done strictly in sequence | Lanes by area run in parallel when their files do not overlap. |
| Agents stop at every doubt | Decide, log, continue; doubts are reviewed at the demo. |
| Endless adjustment loops | At most two adjustment rounds; the rest is the next slice. |
| Slices that keep growing | A size budget of reviewable lines (`limits.slice_max_changed_lines`, with lockfiles, snapshots and generated code left out). A slice that cannot be smaller without losing its demo declares its own budget at G1; past the budget, the build asks before moving the remaining lanes to the next slice. |
| Many loose slices and no sense of progress | Optional milestones group slices toward one goal with an exit criterion, and the active milestone's route gives the order of the next ones; `/spekko:status` shows how far along it is. |
| Broken references found by people | `spekko-lint` finds duplicate, undefined and removed IDs in seconds, at Close and in CI. |
| Review only by reading | Review is automatic and risk-based: critical areas get tests first and their own review, the rest one pass per slice. |

## Greenfield and brownfield

**Greenfield.** `/spekko:init` sets up the project; the first slice is a
*walking skeleton*: the thinnest end-to-end path through the real stack, with
the automatic gate and CI working. The product description stays short; the
specs grow with the slices.

**Brownfield.** `/spekko:init` detects existing code and `/spekko:map` writes a
short map of the system as it is (stack, layout, commands, conventions,
hotspots) and an inventory of capabilities. Detailed `as-is` specs are written
only for areas a slice is about to change. Before changing legacy behavior in a
critical area, characterization tests pin down what it does today.

## Three independent settings

Spekko adapts along three axes, each set in `spekko/config.yaml`:

| Setting | Decides | Values |
|---|---|---|
| `profile` | how much process and verification a slice gets | lite, standard, strict |
| `control.level` | how much the agent decides on its own | guided, recommended, auto, pilot |
| `git.autonomy` | what the agent does in Git without asking | push, commit, ask |

A prototype can run `lite` + `auto`; a payment system `strict` + `guided`; most
work `standard` + `recommended`. The settings are independent, so any
combination works.

### Control levels

- **guided**: the maintainer decides. Every design choice is asked, with the
  recommendation first; both gates wait; the build pauses after each lane.
- **recommended** (default): the agent takes its recommendation, logs it as an
  assumption, and continues; it stops at the two gates.
- **auto**: the agent runs shape, build and close of one slice in one go and
  opens the pull request (or the local hand-off) with the demo guide and
  every assumption. That is where the maintainer reviews.
- **pilot**: the agent goes on slice after slice along the milestone's route
  and stops only for business decisions: a rule the product and the specs do
  not settle (what the system does, for whom, in what order, with what
  limit), a change of scope, a hard stop, or a kind in `control.ask_on`.
  Technical choices become `[ASSUMED:technical]`. In a project without a
  remote and with `git.merge: agent-local`, the close merges the slice and
  shapes the next one; with a remote, the pilot stops at each pull request.
  The maintainer reviews everything at once, in one report at the end of the
  milestone.

The skills of the loop chain into each other only at `auto` and `pilot`;
started by the agent at another level, a skill stops and shows the command.
Whatever the level, the hard stops hold: a constitution rule at stake, a
blocking open decision, an irreversible action, a gate that keeps failing. The
main branch is never merged by the agent, except the pilot's local merge.
`control.ask_on` names kinds of decision that are always asked (new
dependencies, rule changes, expensive decisions...), and a flag in any skill
(`/spekko:build --guided`) changes the level for one run. Details: [`reference/control.md`](../reference/control.md).

### Profiles

- **lite**, for prototypes and spikes: acceptance criteria may live in the
  slice file, self-review only.
- **standard**, the default: capability specs, tests first only in critical
  areas, one automatic review per slice.
- **strict**, for systems where defects are expensive: an architecture check on
  critical slices, traceability that blocks the close, a security sweep, and a
  required CI.

The exact differences are in [`reference/profiles.md`](../reference/profiles.md).

## Packs

The core stays the same for every project. What only some projects need comes
in packs, listed under `packs:` in the config; a pack adds steps and checks to
the skills only when it is enabled, so other projects carry no weight.

- **ai**: for machine learning, LLM applications, RAG and agents. Acceptance
  criteria can be metrics with a threshold on an evaluation set
  (`metric recall >= 0.85 on eval "harvest-2025-val"`); evaluations run in the
  slow gate and their results are kept in the slice file; `demo.kind: model`
  shows metrics before and after with examples of hits and misses; tracked
  datasets and prompts make a change of data or prompt a change of behavior.
  [`reference/packs/ai.md`](../reference/packs/ai.md)
- **security**: threats as acceptance criteria in slices that touch a critical
  area, dependency and secret audits in the slow gate, a review checklist, and
  a sweep whenever a critical area changes.
  [`reference/packs/security.md`](../reference/packs/security.md)
- **data**: migrations with every model change, expand and contract for live
  data, a migrations check in the fast gate, and upgrade tests from the last
  release. [`reference/packs/data.md`](../reference/packs/data.md)
- **delivery**: container and CI rules, build and smoke tests of the release
  artifact in the slow gate, rollback notes, and deploys left to CI/CD and
  people. [`reference/packs/delivery.md`](../reference/packs/delivery.md)

## From a study project to commercial software

The same method serves a weekend experiment and a product with users,
because the settings and packs scale it. `/spekko:init` proposes a preset as a
starting point ([`reference/presets.md`](../reference/presets.md)):

| Preset | Starting point |
|---|---|
| `personal` | `lite` + `recommended`, few files, and a demo guide that explains how each slice works |
| `product` | `standard` + `recommended`, CI offered |
| `commercial` | `strict` + `recommended`, Git commits only, the security, data and delivery packs, CI written |

## Related work

Spekko takes ideas from other spec-driven methods and leaves out what would
bring back ceremony or the waterfall:

| Method | Taken | Left out |
|---|---|---|
| [OpenSpec](https://openspec.dev/) | specs per capability as the source of truth; deltas grouped as added, modified and removed; brownfield first | requirements identified by title rather than by stable ID |
| [GitHub Spec Kit](https://github.com/github/spec-kit) | a constitution checked at planning time with justified exceptions; a consistency analysis before building; explicit clarification markers | separate research, data model, contract and quickstart documents for every feature |
| [BMad Method](https://github.com/bmad-code-org/bmad-method) | depth that scales with the stakes; assumptions marked for a person to confirm; built is not done; a size budget per build; retrospectives | a ticket tree of initiatives, epics and stories, and a cast of personas |
| [GAAI](https://github.com/digipulse-engineering/GAAI-framework) | a deterministic structural check run in CI; context loaded on demand rather than all at once | a daemon for parallel delivery and a multi-category memory |
