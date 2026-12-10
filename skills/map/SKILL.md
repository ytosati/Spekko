---
name: map
description: Map an existing code base for Spekko. Without an argument, writes spekko/context.md (stack, layout, verified commands, conventions, hotspots) and the capability inventory in spekko/product.md. With a capability or path, writes an as-is spec of that area only. Use for brownfield projects, before the first slice and whenever a slice is about to touch an area with no spec.
disable-model-invocation: true
argument-hint: "[optional: capability name or path]"
---

Map the system as it is. Follow `${CLAUDE_PLUGIN_ROOT}/reference/operating-rules.md`.
Argument: $ARGUMENTS. Read-only for code: this skill writes only under `spekko/`.

## Whole system (no argument)

1. Run one `spekko:mapper` agent per top-level area (in parallel when there are
   several), each asked for: purpose, entry points, data flow, external
   systems, conventions, tests and hotspots with file evidence, in at most 40
   lines.
2. Verify the commands yourself: run each test, type-check and lint command
   once; record which work and how long they take. Fix `commands:` in the
   config to the ones that work.
3. Write `spekko/context.md` from `${CLAUDE_PLUGIN_ROOT}/templates/context.md`.
   Keep it under about 200 lines: a map, not a manual.
4. Fill the capability table of `spekko/product.md`: one row per capability a
   user would recognize, with a proposed prefix and status `as-is`, and no spec
   file yet.
5. Add to the roadmap's "Later" the hotspots worth a slice, one line each.

## One area (argument given)

1. Find the code of the capability or path. Run one `spekko:mapper` agent on
   it, asked to list the behavior the code enforces today, with file and
   symbol for each, and the tests that cover it.
2. Write `spekko/specs/<capability>.md` from the spec template with
   `Status: as-is`. Each observed rule is marked `[AS-IS]`; contradictions and
   surprising behavior go to "Open questions" with the evidence.
3. Mark rules that no test covers: in a critical area, these are the first
   candidates for characterization tests in the slice that changes them.

## Finish

Commit the map on the current work branch (or `chore/map-<area>`), per
`${CLAUDE_PLUGIN_ROOT}/reference/git.md`, with `docs(spekko): map <area>`.
Report in a few lines: what was mapped, the main hotspots, the unknowns, and
the suggested first slice.
