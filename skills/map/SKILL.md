---
name: map
description: Map existing code for Spekko. Without an argument, writes spekko/context.md, a one-page map of the system with the commands that were verified. With an area or path, explains how it works today and, in a critical area, writes the rules it enforces. Use in an existing project before the first change, and before changing a part nobody remembers. Only in projects that have spekko/config.yaml.
argument-hint: "[optional: area or path]"
---

Map the code as it is: describe, do not judge or fix. Follow
`${CLAUDE_PLUGIN_ROOT}/reference/operating-rules.md`. Argument: $ARGUMENTS.
Write only under `spekko/`.

## Whole system (no argument)

1. **Try the commands.** When the dependencies of the project are not installed,
   ask before installing them, naming the commands, unless that was answered in
   the setup. Run each test, type-check, lint, audit and run command once, the
   slow ones in the background, and stop one that passes ten minutes: when the CI
   runs it, its last result there is enough. Correct `commands:` in the config,
   and record in the map which work and how long they take.
2. **Keep the fast gate fast.** When `commands.test` takes longer than
   `limits.fast_gate_minutes`, find what is slow (an end-to-end folder, a marker,
   the slowest tests). Leave in `commands.test` what fits, and put the whole
   suite in `commands.test_full`. Record in the map whether a CI workflow runs the
   whole suite, when, and how long it takes there, and say in the report how it
   was divided.
3. **List what already fails** under "Already failing" in the map, each test and
   each finding of the audit by name, never a whole command: the reason, and
   whether it fails everywhere or only on this computer. Do not fix it here. Add
   each fix to the deliveries of `spekko/product.md`, small when it can be, and
   before the first one when it is a security finding or hides other failures.
   Say it in the report, so that the maintainer can take one out. The list is
   made once: when it exists, take out what passes now, and treat a new failure as
   the operating rules say.
4. Read the code: yourself in a small project, or with one `spekko:mapper` per
   top-level area, in parallel, in a large one.
5. Write `spekko/context.md` from `${CLAUDE_PLUGIN_ROOT}/templates/context.md`:
   one page, at most 80 lines. It tells where things are and what is risky, not
   what the code already says.
6. Fill the goal and the users in `spekko/product.md` when they are empty and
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
