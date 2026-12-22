---
name: map
description: Map existing code for Spekko. Without an argument, writes spekko/context.md, a one-page map of the system with the commands that were verified. With an area or path, explains how it works today and, in a critical area, writes the rules it enforces. Use in an existing project before the first change, and before changing a part nobody remembers. Only in projects that have spekko/config.yaml.
argument-hint: "[optional: area or path]"
---

Map the code as it is: describe, do not judge or fix. Follow
`${CLAUDE_PLUGIN_ROOT}/reference/operating-rules.md`. Argument: $ARGUMENTS.
Write only under `spekko/`.

## Whole system (no argument)

1. Run each test, type-check, lint and run command once. Record which work and
   how long they take, and correct `commands:` in the config.
2. Read the code: yourself in a small project, or with one `spekko:mapper` per
   top-level area, in parallel, in a large one.
3. Write `spekko/context.md` from `${CLAUDE_PLUGIN_ROOT}/templates/context.md`:
   one page, at most 80 lines. It tells where things are and what is risky, not
   what the code already says.
4. Fill the goal and the users in `spekko/product.md` when they are empty and
   the code or the documents show them.

## One area

1. Find its code and its tests, with one `spekko:mapper`.
2. Explain it as the mode says: what it does, how data flows, the behavior it
   enforces today, what no test covers, and what is surprising.
3. In a critical area, write that behavior in `spekko/specs/<name>.md` with
   `Status: as-is`, each rule marked `[AS-IS]`, and the open questions as
   `[DECIDE]`.

## Finish

- Nothing written: just answer.
- On a work branch: commit there (`docs(spekko): map <area>`) and do not save.
  The unfinished work on it is not accepted yet.
- On the main branch: commit on `docs/map-<area>` and save as the mode says.

Report in a few lines: what was mapped, the main risks, what could not be
determined.
