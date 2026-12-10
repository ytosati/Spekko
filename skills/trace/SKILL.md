---
name: trace
description: Derive traceability from rules and acceptance criteria to slices, tests and code, and list the gaps. Read-only. Use when the maintainer asks for coverage or traceability, and from /spekko:close.
argument-hint: "[optional: slice id or capability prefix]"
allowed-tools: Read, Grep, Glob
---

Build the traceability view for $ARGUMENTS (default: every capability).
Read-only: edit nothing. Traceability is derived, never kept by hand.

1. List the rules and acceptance criteria in `spekko/specs/` (limited to the
   slice's spec delta or the prefix when given), with their markers
   (`[DECIDE]`, `[ASSUMED]`, `[AS-IS]`, `Removed.`).
2. For each ID: the slices whose tasks cite it (`spekko/slices/`), the tests
   that cite it (search test files for the ID, case-insensitive, with `-` or
   `_`), the evaluations that cite it (the same search in `evals.paths`, ai
   pack), and, for rules, the code that enforces it (search; cite file and
   symbol). A test or an evaluation citing the ID counts as coverage; for a
   metric criterion, also show the last recorded value from "Eval results".
3. Table: ID | slices | tests | code | status (`covered`, `partial`,
   `missing`, `planned`). A rule whose remaining work is in a roadmap item is
   `planned`, not missing.
4. Gaps: rules with no acceptance criterion; criteria with no rule; delivered
   IDs with no test or evaluation; tests or evaluations citing IDs that do not
   exist or were removed; open `[DECIDE]`. With the ai pack: metric criteria
   naming an evaluation set not declared under `tracked.datasets`, and tracked
   datasets or prompts that no criterion uses.
5. Summary in the conversation language: coverage numbers, the three most
   important gaps and the next action for each.

Mark what you could not verify as "not verified".

When `tutorial: true` is set in `spekko/config.local.yaml` or
`spekko/config.yaml`, also follow `${CLAUDE_PLUGIN_ROOT}/reference/tutorial.md`.
With `experience.version: simplified`, follow
`${CLAUDE_PLUGIN_ROOT}/reference/experience.md`.
