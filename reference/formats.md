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
  roadmap.md           Now / Next / Later / Done
  decisions.md         why a protection or convention exists
  standards/code.md    code standards
  standards/git.md     git standards
  specs/<capability>.md
  slices/<id>-<name>.md
```

A capability spec that outgrows `limits.spec_max_lines` becomes a folder,
`specs/<capability>/`, with one file per sub-capability and the same prefix.

## Identifiers

| Item | Format | Example | Notes |
|---|---|---|---|
| Capability prefix | 2 to 5 uppercase letters | `AUTH`, `CARD` | declared in the spec header; unique |
| Rule | `<PREFIX>-R<n>` | `AUTH-R3` | behavior that must always hold |
| Acceptance criterion | `<PREFIX>-AC<n>` | `AUTH-AC7` | a concrete example that becomes a test |
| Slice | `S<n>` | `S4` | numbered in the order slices are shaped |
| Task | `S<n>-T<m>` | `S4-T2` | numbered inside the slice |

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

Status: shaping | approved | building | proving | closed
Branch: slice/s4-<name> · Capabilities: AUTH, CARD

## Goal
## Demo
## Spec delta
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

Task lines stay one line each. A task needs more text only when the next agent
could not build it from the cited rules.

## Roadmap

```markdown
## Now
- S4 Library and versions — building
## Next
- Art: generate art for a saved card — demo: ...
## Later
- Collection
## Done
- S3 First card (2026-11-29)
```
