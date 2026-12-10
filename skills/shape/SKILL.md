---
name: shape
description: Shape the next slice - goal, demo, spec delta, expensive decisions, risks and a short task list grouped into lanes - then stop at gate G1 for the maintainer's approval. Creates the slice branch. Use when the maintainer asks to plan, start or shape the next slice or a given roadmap item. Runs when the maintainer asks, or when another Spekko skill chains into it at control level auto or pilot.
argument-hint: "[optional: roadmap item or idea] [--guided | --recommended | --auto | --pilot]"
---

First, the chaining check of `${CLAUDE_PLUGIN_ROOT}/reference/control.md`
("Chaining"): when this skill was chained and the resolved level does not
chain into it, stop and show the command.

Shape one slice. Follow `${CLAUDE_PLUGIN_ROOT}/reference/operating-rules.md`,
the active profile in `${CLAUDE_PLUGIN_ROOT}/reference/profiles.md`, the
control level in `${CLAUDE_PLUGIN_ROOT}/reference/control.md` and the formats
in `${CLAUDE_PLUGIN_ROOT}/reference/formats.md`. Input: $ARGUMENTS, or,
with no idea given, the first open item of the active milestone's route
(the first "Next" item when there is no route) in `spekko/roadmap.md`.

## 1. Pre-flight

1. `git status`: clean tree. If a slice is in "Now" and not closed, stop and
   say so (offer `/spekko:build` or `/spekko:close`). If the main branch has
   no `spekko/config.yaml` yet (the setup is not merged), stop and give the
   step that merges it: its pull request, or the hand-off of the git
   reference.
2. Built is not done. For each slice with status `closed`, check whether its
   branch is merged into the main branch (`git branch --merged <main>`, after a
   fetch when there is a remote, or the pull request state). Merged: set it to `done` and move it to
   "Done" in the roadmap, in this shape's commit. Not merged: say so; the new
   slice may still start, from the main branch as it is. A milestone marked
   `exit met` whose last slice is now merged becomes `done (<date>)`; propose
   the next planned milestone as active, with its exit criterion and a
   first route (formats: roadmap), as a G1 question.
3. Read `spekko/product.md`, the roadmap, and the specs of the capabilities the
   item touches (search by prefix). In a brownfield project, an area the slice
   changes that has no spec gets a quick as-is spec first (the "One area" steps
   of `/spekko:map`), limited to the behavior the slice touches.

## 2. Draft the slice

Next slice ID: one above the highest in `spekko/slices/` (a route item
normally has it already; a slice outside the route renumbers the open route
items). Write
`spekko/slices/s<n>-<name>.md` from `${CLAUDE_PLUGIN_ROOT}/templates/slice.md`:

- **Goal and demo.** The demo is run in the system (screens, API calls or CLI,
  per `demo.kind`). The slice is the smallest increment that makes the demo
  true. The first slice of a greenfield project is a walking skeleton.
- **Milestone.** The active milestone when the item serves it, otherwise
  `none` (formats: roadmap).
- **Size.** Estimate the reviewable lines (formats: size budget). Over
  `limits.slice_max_changed_lines`, make the slice smaller first; when that
  would lose the demo, write the `Budget:` line with the lines and the reason,
  and ask about it at G1.
- **Spec delta.** Edit the capability specs directly (new IDs, changed rules,
  `Removed.` for removed ones) and summarize the IDs here under ADDED,
  MODIFIED and REMOVED, with their files. Acceptance
  criteria are concrete Given/When/Then examples, or metrics on an evaluation
  set when behavior is measured (ai pack). Create a spec from the template
  when the capability has none, and add it to the product table. Datasets and
  prompts the slice will change go under "Tracked artifacts" (ai pack).
- **Constitution check.** The constitution rules the slice puts at stake and
  how it keeps them. An exception needs a reason and is a G1 question.
- **Expensive decisions.** Name each one the slice makes, with the choice and
  the reason; they go to `spekko/decisions.md` at close.
- **Tasks.** One line each, grouped by lane (area of `areas:`), with `Covers:`
  IDs and an observable `Done when:`. Lanes that share files are merged.
  More tasks than `limits.slice_max_tasks` means the slice is split: keep the
  first part, move the rest to the route as the next item (or to "Next").
- **Risks and new dependencies.**

## 3. Checks

- Consistency (every profile, read-only, done by you): every task covers at
  least one ID, or says `Covers: none (chore)`; every ADDED or MODIFIED
  acceptance criterion has a task; every new rule has an acceptance
  criterion (profiles standard and strict); `bash spekko/bin/spekko-lint.sh`
  passes. Fix the shape until it does.
- Spec review: run `spekko:spec-reviewer` on the spec delta when the profile
  asks for it. Apply findings that are clear; turn the rest into `[DECIDE]`
  items.
- Architecture check: run `spekko:architect` when the profile asks for it. Keep
  its recommendation in "Expensive decisions".
- Classify each ambiguity as business or technical (formats: markers).
  Then follow the control level: at `guided`, gather them as questions for
  G1; at `recommended` and `auto`, resolve them by the simplest reading
  (`[ASSUMED:<kind>]`); at `pilot`, resolve the technical ones that way and
  ask the business ones in one round before going on. Kinds in
  `control.ask_on` are always questions. Only what cannot be assumed stays
  `[DECIDE:<kind>]`.

## 4. Branch and gate G1

1. Create the slice branch (`${CLAUDE_PLUGIN_ROOT}/reference/git.md`), move
   the item to "Now" in the roadmap (with its milestone, `(M<n>)`; its route
   item stays, marked as the current one), and commit the shape
   (`docs(spec): shape S<n> <name>`, `Refs: S<n>`).
2. Present the shape in the conversation language, readable in five minutes:
   goal, demo, milestone and its progress, the budget if one is set, spec
   delta (ADDED, MODIFIED, REMOVED, one line each),
   constitution exceptions if any, expensive decisions, risks, lanes with task
   count, new dependencies, and the questions.
3. Gate G1, by control level:
   - `guided` and `recommended`: **stop** and ask for approval or corrections
     (with the questions in the same round). Apply corrections and show only
     what changed. On approval, set the status to `approved`.
   - `auto` and `pilot`: set the status to `approved` and continue straight
     into `/spekko:build` with the level as flag (`--auto`, `--pilot`),
     unless a hard stop, an `ask_on` question or, at `pilot`, a business
     question is open.
