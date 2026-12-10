---
name: build
description: Build the approved slice in one run - lanes in parallel where their areas do not overlap, tests first in critical areas, the automatic gate and a commit per task, one automatic review at the end - then walk the demo and hand over the demo guide for gate G2. Use when the maintainer approves a shape or asks to build, continue or run a slice or some of its tasks. Runs when the maintainer asks, or when another Spekko skill chains into it at control level auto or pilot.
argument-hint: "[optional: task IDs, e.g. S4-T2,S4-T3] [--guided | --recommended | --auto | --pilot]"
---

First, the chaining check of `${CLAUDE_PLUGIN_ROOT}/reference/control.md`
("Chaining"): when this skill was chained and the resolved level does not
chain into it, stop and show the command.

Build the slice in "Now" of `spekko/roadmap.md`. Follow
`${CLAUDE_PLUGIN_ROOT}/reference/operating-rules.md`, the active profile in
`${CLAUDE_PLUGIN_ROOT}/reference/profiles.md`, the control level in
`${CLAUDE_PLUGIN_ROOT}/reference/control.md` and
`${CLAUDE_PLUGIN_ROOT}/reference/git.md`. Arguments: $ARGUMENTS.

Do not stop between tasks. Stop only for the hard stops, the `control.ask_on`
kinds, and the checkpoints of the control level.

## 0. Pre-flight

1. On the slice branch, clean tree. Slice status `approved` or `building` (a
   `shaping` slice needs G1 first, except at control level `auto` or
   `pilot`). No open `[DECIDE]` in the tasks to build (at `pilot`, no open
   business one; a technical one is resolved and becomes
   `[ASSUMED:technical]`).
2. Set the status to `building`. List the pending tasks by lane, in a few
   lines, and start.

## 1. Plan the run

- Lanes whose `areas` paths do not overlap run in parallel. A lane of one or
  two small tasks with no critical area is done directly, without a subagent.
- Inside a lane, tasks run in order.
- A task in a critical area (profiles standard and strict) first gets a
  `spekko:qa` agent that writes failing tests from the cited IDs.
- In the strict profile, a brownfield change to legacy behavior first gets
  characterization tests of the current behavior.

## 2. Run the lanes

For each lane, one agent (the area's `agent:`; default `spekko:implementer`),
started in the background when lanes run in parallel, with a brief per the
operating rules. When a lane reports:

1. Run the fast gate for its area. On failure, send the failures back to the same
   agent or fix directly, at most `limits.fix_rounds` rounds; never weaken a
   test.
2. Critical area: one `spekko:reviewer` pass on the task's diff; fix high and
   medium findings.
3. Commit each task (one commit per task; in lite, one per lane is fine), tick
   it in the slice file, and append the lane's `[ASSUMED]` decisions to
   "Decisions taken". Push per autonomy after each lane.
4. At control level `guided`, checkpoint: show what the lane did and its
   decisions, and wait before starting the next lane (lanes already running in
   parallel finish first).
5. Size budget: after each lane, measure the slice's reviewable size and
   compare it with its budget (`${CLAUDE_PLUGIN_ROOT}/reference/formats.md`,
   size budget). Past it with lanes left: at `guided` and `recommended`, stop
   and ask whether to move the remaining lanes to the next slice (say what
   the demo keeps) or go on; at `auto`, go on, and record the overrun under
   "Decisions taken" and in the pull request body. Never split a task or a
   file.

Shared files that lanes reported (lockfiles, root configuration) are changed
by you, between lanes.

## 3. Review the slice

1. Run the whole fast gate.
2. One `spekko:reviewer` pass on `git diff <main>...HEAD` (profile lite:
   self-review with the reviewer's checklist; strict: on the strongest model).
3. Fix small findings at once (commit `fix(...)`, `Refs: S<n>`). The rest, by
   control level: `guided` asks fix now or roadmap; `recommended` writes them
   under "Review findings" with a proposal for G2; `auto` fixes the medium ones
   it can within `limits.fix_rounds` and sends the rest to the roadmap.

## 4. Prove

1. Set the status to `proving`. Run the **slow gate** (`commands.e2e`,
   `eval`, `audit`, `build`, `smoke`, when set), asking first for kinds in
   `control.ask_on` (for example `paid-eval`). Record evaluation runs under
   "Eval results". A failing slow gate gets its own attempts
   (`limits.eval_rounds` for metrics, `limits.fix_rounds` otherwise), then it
   is a hard stop.
2. Start the system with `commands.run` in the background when the demo
   needs it, walk every demo step yourself, and then stop the process you
   started (only that one):
   - `ui`: open `demo.url` in the browser pane; check each new or changed
     screen at every `demo.viewports` width; take screenshots of the key
     states;
   - `api` / `service`: call the endpoints of the demo and compare with the
     acceptance criteria;
   - `cli` / `library`: run the commands or a short script of the demo;
   - `model`: the model demo of the ai pack: metrics before and after against
     their thresholds, and examples of hits and misses from the evaluation
     report.
3. Run `prove.extra_checks`. Fix what is broken, then commit and push.
4. Hand over the **demo guide**, in the conversation language:
   - how to start the system (each command in its own code block);
   - what is new, in a few bullets;
   - slow gate results (for the ai pack, the metrics table: before, after,
     threshold, result);
   - numbered demo steps: what to do and what to see, with screenshots when
     available;
   - decisions taken (`[ASSUMED]`) and open review findings, each answerable
     with keep/change;
   - known limits;
   - with `prove.explain: true`, a short "How it works": the path through the
     code, the concepts the slice used, and where to read more.
5. Gate G2, by control level:
   - `guided` and `recommended`: **stop** and ask for acceptance or notes.
     Notes go to `/spekko:adjust`; acceptance goes to `/spekko:close`.
   - `auto` and `pilot`: continue into `/spekko:close` with the level as
     flag; the demo guide goes into the close report (the pull request body,
     or the local hand-off), and notes come later through `/spekko:adjust`
     on the same branch.

With task IDs as argument, build only those and stop after step 2 with a short
report.
