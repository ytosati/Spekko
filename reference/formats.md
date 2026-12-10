# Formats and identifiers

Every Spekko artifact lives under `spekko/` in the project. Templates are in the
plugin's `templates/` folder.

## Layout

```
spekko/
  config.yaml          profile, packs, control, commands, areas, git, limits
  config.local.yaml    personal overrides (not committed)
  constitution.md      non-negotiable rules and decisions already made
  product.md           goal, users, scope, out of scope, glossary, capabilities
  context.md           brownfield only: the system as it is (from /spekko:map)
  roadmap.md           Milestones / Now / Next / Later / Done
  decisions.md         why a protection or convention exists
  standards/code.md    code standards
  standards/git.md     git standards
  specs/<capability>.md
  slices/<id>-<name>.md
```

A capability spec that outgrows `limits.spec_max_lines` becomes a folder,
`specs/<capability>/`, with one file per sub-capability and the same prefix.

## Fixed markers

The skills and `spekko-lint` find their way through the files under
`spekko/` by fixed markers. These stay in English, exactly as the templates
write them, whatever `language.artifacts` is; everything else (titles,
names, sentences) is written in that language.

- Section headings (`##` and `###`), such as `## Milestones`, `## Now`,
  `## Tasks`, `### ADDED`, `### Lane: <area>`. The `#` title of a file is
  content: `# S4: Cadastro de produtos`.
- Field labels and their fixed values: `Status:`, `Branch:`,
  `Capabilities:`, `Milestone:`, `Budget:`, `Prefix:`, `Owner area:`,
  `Covers:`, `Done when:`, the `Route` line, statuses (`shaping`, `active`,
  `done`...), `Removed.` and the `metric ... on eval` form.
- Markers and IDs: `[DECIDE]`, `[ASSUMED]` (and their kinds,
  `[DECIDE:business]`, `[ASSUMED:technical]`), `[AS-IS]`, `M2`, `S4`,
  `AUTH-R1`.

For example, in a pt-BR project:

```markdown
## Milestones
- M1 Primeira versão — active — exit: uma pessoa cadastra um produto e o vê na lista
```

## Identifiers

| Item | Format | Example | Notes |
|---|---|---|---|
| Capability prefix | 2 to 5 uppercase letters | `AUTH`, `CARD` | declared in the spec header; unique |
| Rule | `<PREFIX>-R<n>` | `AUTH-R3` | behavior that must always hold |
| Acceptance criterion | `<PREFIX>-AC<n>` | `AUTH-AC7` | a concrete example that becomes a test |
| Slice | `S<n>` | `S4` | numbered in the order slices are shaped |
| Task | `S<n>-T<m>` | `S4-T2` | numbered inside the slice |
| Milestone | `M<n>` | `M2` | optional; numbered in the order milestones are planned |

- Identifiers are stable. A new item gets the next free number; a removed item
  is marked `Removed.` and its number is never reused.
- A test that protects a rule or criterion cites its ID in its name or
  docstring (for example `test_auth_ac7_locked_account_cannot_sign_in`).
  Traceability is derived from these citations.
- Commits cite the task in a footer: `Refs: S4-T2`. Adjustments after the demo
  cite the slice: `Refs: S4`.

## Markers

| Marker | Meaning | Who clears it |
|---|---|---|
| `[DECIDE]` | an open decision that blocks building the item | the maintainer, at G1 |
| `[ASSUMED]` | a decision the agent took by the simplest reading | the maintainer, at G2 (kept, or changed) |
| `[AS-IS]` | behavior observed in existing code, not yet confirmed as intended | the maintainer, when a slice touches it |

`[DECIDE]` and `[ASSUMED]` carry a kind, `[DECIDE:business]` or
`[DECIDE:technical]`:

- **business**: what the system does, for whom, in what order, with what
  limit; a rule or acceptance criterion that `product.md` and the specs do
  not settle; a change of scope. For example: how the list orders accented
  names.
- **technical**: how it is built: a library already approved, the file
  layout, names, the internal schema, the environment, the order of the
  tasks.

A marker without a kind counts as business. At control level `pilot`, only a
business `[DECIDE]` stops the work; a technical one is resolved by the
recommendation and becomes `[ASSUMED:technical]`.

## Capability spec

```markdown
# <Capability name>

Prefix: AUTH · Status: draft | active | as-is · Owner area: <area>

## Purpose
One paragraph: what this capability lets a person do.

## Rules
- AUTH-R1: ...

## Acceptance criteria
- AUTH-AC1 (AUTH-R1): Given ..., when ..., then ...

## Open questions
- [DECIDE] ...
```

Specs describe behavior, not solutions: no table names, routes or libraries,
unless the behavior is itself a public contract.

### Metric acceptance criteria (ai pack)

When behavior is measured rather than asserted, an acceptance criterion is a
metric with a threshold and an evaluation set:

```
- IRRIG-AC4 (IRRIG-R2): metric recall >= 0.85 on eval "harvest-2025-val"
```

Grammar: `metric <name> <op> <threshold> on eval "<dataset id>"`; `<op>` is
`>=`, `<=`, `>`, `<` or `==`; the threshold is a number; the dataset ID is
declared under `tracked.datasets` in the config. An evaluation that cites the
ID covers the criterion. Details: [`packs/ai.md`](packs/ai.md).

## Slice file

```markdown
# S4: <name>

Status: shaping | approved | building | proving | closed | done
Branch: slice/s4-<name> · Capabilities: AUTH, CARD · Milestone: M2
Budget: 1400 lines — the walking skeleton sets up every layer at once

## Goal
## Demo
## Spec delta
### ADDED
- AUTH-R4, AUTH-AC9 (specs/auth.md): one line each
### MODIFIED
- AUTH-R2 (specs/auth.md): what changes
### REMOVED
- AUTH-AC3 (specs/auth.md): why
## Constitution check
## Expensive decisions
## Risks
## Tasks
### Lane: <area>
- [ ] S4-T1: <what> — Covers: AUTH-AC2 — Done when: <observable result>
## Decisions taken
## Review findings
## Eval results
| Run | AC | Metric | Value | Threshold | Result | Dataset version | Date |
## Learnings
```

"Eval results" exists only when the ai pack is enabled; "Tracked artifacts"
under the spec delta lists the datasets and prompts the slice changes, with
the old and new version.

- **Spec delta.** The specs themselves are edited on the slice branch; the
  delta is the summary to review, grouped as ADDED, MODIFIED and REMOVED, with
  the file of each ID. Empty groups are left out.
- **Constitution check.** The constitution rules the slice puts at stake, one
  line each with how the slice keeps them. An exception is allowed only with a
  reason and the maintainer's approval at G1, and it is recorded in
  `spekko/decisions.md`.
- **Milestone.** The milestone the slice serves, or `none`.
- **Size budget.** The reviewable size of a slice is
  `git diff --shortstat <main>...HEAD -- . ':(exclude,glob)<pattern>' ...`,
  one exclude per `limits.size_exclude` pattern, so lockfiles, snapshots and
  generated code do not count. The budget is `limits.slice_max_changed_lines`.
  A slice that cannot be made smaller without losing its demo (the walking
  skeleton, scaffolding, one large screen) gets a `Budget:` line at the
  shape, with the lines it expects and why; the maintainer approves it at G1.
  The build measures the size after each lane, never inside one, and asks
  before moving work out of the slice.
- **Status.** `closed` means the agent finished: gates passed, pull request
  open. `done` means merged into the main branch; only the merge makes a slice
  done, and the next `/spekko:shape` records it.

## Structural checks

`spekko-lint` (`spekko/bin/spekko-lint.sh`, copied by `/spekko:init`) checks
what can be checked without judgment, and runs at Close and in CI:

- an ID defined twice, or with a prefix other than its file's;
- a prefix used by two capabilities;
- a citation, in any file, of an ID the specs do not define (a removed one is
  a warning);
- a metric criterion that does not follow the grammar, or names an
  evaluation set not declared under `tracked.datasets`;
- an open `[DECIDE]` in a slice whose status is past `shaping`;
- a slice that names a milestone the roadmap does not list, or a roadmap
  whose `## Milestones` heading was translated;
- a spec over `limits.spec_max_lines` (a warning).

Only uppercase IDs with a prefix the specs declare are checked, so unrelated
tokens are never reported; lowercase citations in test names are left to
`/spekko:trace`.

Task lines stay one line each. A task needs more text only when the next agent
could not build it from the cited rules.

## Roadmap

```markdown
## Milestones
- M1 First card — done (2026-11-29) — exit: a person creates and saves a card
- M2 Cards with art — active — exit: every saved card shows art made for it
  Route (provisional; tasks come from /spekko:shape):
  - [x] S4 Library and versions — a person sees each version of a card
  - [ ] S5 Art prompt — a person gets art made from a card's text — building
  - [ ] S6 Art storage — the art survives a restart — `/spekko:shape art storage`
  - [ ] S7 Art for older cards — cards saved before M2 show art too — `/spekko:shape art for older cards`
- M3 Collection — planned
## Now
- S5 Art prompt (M2) — building
## Next
- S6 Art storage (M2) — demo: the art survives a restart
- S7 Art for older cards (M2) — demo: a card saved before M2 shows art
## Later
- Trading between players
## Done
- S4 Library and versions (M2) (2026-12-02)
- S3 First card (M1) (2026-11-29)
```

Milestones are optional; a roadmap without them works the same.

- A **milestone** groups the slices that reach one goal. Its exit criterion
  is something a person can check end to end, written like a demo.
- Status `planned`, `active`, `exit met`, or `done (<date>)`. One milestone is
  active at a time, and only its work is planned as slices (rolling wave);
  later milestones stay one line.
- The active milestone has a **route**: the ordered, provisional list of
  slices that lead to its exit criterion, three to six at first. One line
  each: ID, name, what a person can do when the slice is done, and the
  suggested command (`/spekko:shape <name>`); `[x]` when closed. A route has
  no tasks: they are written by `/spekko:shape`, one slice at a time. It is
  the guide for what to ask next: "Next" is its first one or two open items,
  and `/spekko:shape` without an idea takes the first.
- The route changes with what is learned: each close revises the open items
  (reorder, merge, split, drop). IDs of items not shaped yet are provisional
  and renumbered in order when the route changes or a slice outside it takes
  the next ID; a shaped slice keeps its ID.
- A slice of a milestone carries it in its roadmap line, `(M2)`, and in its
  file header. Progress is the route's closed items out of all its items.
- The milestone's exit is met when the slice that completes the exit
  criterion closes. It is `done` when that slice is merged; the next
  `/spekko:shape` records it and proposes the next planned milestone as
  active, with its exit criterion, for the maintainer to confirm.
