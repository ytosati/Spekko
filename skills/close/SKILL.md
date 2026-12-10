---
name: close
description: Close an accepted slice - full gate, traceability, security sweep when the profile asks, reconcile specs with what was built, record decisions and learnings, update the roadmap, propose the next slice and open the pull request. Use when the maintainer accepts a demo or asks to close or finish a slice. Runs when the maintainer asks, or when another Spekko skill chains into it at control level auto or pilot.
argument-hint: "[optional: slice id] [--guided | --recommended | --auto | --pilot]"
---

First, the chaining check of `${CLAUDE_PLUGIN_ROOT}/reference/control.md`
("Chaining"): when this skill was chained and the resolved level does not
chain into it, stop and show the command.

Close the slice in "Now" (or $ARGUMENTS). Follow
`${CLAUDE_PLUGIN_ROOT}/reference/operating-rules.md`, the control level in
`${CLAUDE_PLUGIN_ROOT}/reference/control.md`, the active profile in
`${CLAUDE_PLUGIN_ROOT}/reference/profiles.md` and
`${CLAUDE_PLUGIN_ROOT}/reference/git.md`.

## 1. Verify

1. On the slice branch, clean tree, every task ticked (unticked tasks: ask
   whether to move them to the roadmap).
2. Run the whole fast gate and the slow gate (asking first for kinds in
   `control.ask_on`, such as `paid-eval`). The slow gate may reuse a Prove
   run when no commit touched the evaluated code, prompts or data since.
3. Structure: `spekko-lint` (see the operating rules) passes with no errors.
   Traceability: follow `/spekko:trace` limited to the slice's IDs. Strict
   profile: a delivered rule with no test, evaluation or manual check blocks
   the close.
4. Tracked artifacts (ai pack): recompute the hash of each tracked dataset and
   prompt with a hash-only command. A change the slice did not list under
   "Tracked artifacts" is a review finding; a listed one gets its new
   `version` in `spekko/config.yaml`.
5. Security sweep (`/spekko:sweep` steps) when the profile asks for it.

## 2. Learn

1. **Reconcile the specs.** Compare the specs with the code as built: rules
   that changed during build or adjust are updated; `[ASSUMED]` decisions the
   maintainer kept become plain rules or entries in `spekko/decisions.md`;
   `[AS-IS]` rules the slice confirmed lose the marker. Capability status
   moves to `active`.
2. **Record decisions.** Each expensive decision and each kept assumption
   about a protection or convention gets a row in `spekko/decisions.md`.
3. **Learnings.** Two to five lines in the slice file: what the slice taught
   about the spec, the estimates or the plan.
4. **Roadmap.** Mark the slice in "Now" as `closed, PR open` and its route
   item `[x]`; add review findings and moved notes to the route, "Next" or
   "Later". Revise the open route items with what was learned (reorder,
   merge, split, drop; formats: roadmap), and set "Next" to its first one or
   two. Name the next slice in one line (goal, demo and command), from the
   route.
5. **Milestone.** When this slice completes the exit criterion of its
   milestone, mark it `exit met` in the roadmap and add to the report: a
   milestone demo (the exit criterion walked end to end, in a few steps), and
   a retrospective of three to five lines under "Learnings" (what went well,
   what to change in the next milestone). Suggest a release tag; tagging is
   the maintainer's action (delivery pack: its release steps).
6. Set the slice status to `closed`, never `done`: a slice is done when it is
   merged, and the next `/spekko:shape` records it.

## 3. Hand over

1. Commit (`docs(spec): close S<n> <name>`, `Refs: S<n>`) and push per
   autonomy.
2. Open the pull request into the main branch (strict and standard; optional
   in lite) with the body from the git reference; without a remote, the merge
   hand-off of that reference instead. When the slice ran at
   control level `auto` or `pilot`, the body (or the hand-off) also carries
   the demo guide and every `[ASSUMED]` decision, since that is where the
   maintainer sees them first.
3. Report in the conversation language: gate result, traceability summary,
   decisions recorded, the pull request link, the milestone demo and
   retrospective when a milestone was met, and the proposed next slice.
   Merging is the maintainer's action (except step 4); after the merge, `/spekko:shape` starts
   the next slice.
4. At `pilot` (control: "Pilot"):
   - with `git.merge: agent-local` and no remote, merge the slice now, after
     the gates passed, with the two commands of the git reference ("Merge by
     the agent"). Then, while the active milestone's exit is not met, chain
     into `/spekko:shape --pilot`, which takes the next open route item;
   - with a remote, or with `git.merge: maintainer`, stop here with the pull
     request link (or the hand-off): the pilot resumes with
     `/spekko:shape --pilot` after the merge;
   - when the milestone's exit is met, or the pilot stops, give the pilot
     report of the control reference instead of a per-slice report.
