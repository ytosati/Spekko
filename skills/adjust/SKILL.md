---
name: adjust
description: Apply the maintainer's notes after the demo of a slice (gate G2) as one batch, check them in the running system, commit and push, and show the demo steps they touch again. Use when the maintainer gives notes on a demo or asks for adjustments. Runs when the maintainer asks, or when another Spekko skill chains into it at control level auto or pilot.
argument-hint: "[the notes, free text] [--guided | --recommended | --auto | --pilot]"
---

First, the chaining check of `${CLAUDE_PLUGIN_ROOT}/reference/control.md`
("Chaining"): when this skill was chained and the resolved level does not
chain into it, stop and show the command.

Apply notes on the slice in "Now". Follow
`${CLAUDE_PLUGIN_ROOT}/reference/operating-rules.md` and the control level in
`${CLAUDE_PLUGIN_ROOT}/reference/control.md`. Notes: $ARGUMENTS, or the
maintainer's last message. At `guided`, show the classified list of step 2
and wait before applying it.

1. Count the adjustment rounds already in the slice file ("Decisions taken"
   records each round). Past `limits.adjust_rounds`, apply only defects and
   move everything else to the roadmap as the next slice; say so.
2. Turn the notes into a numbered list and classify each:
   - **defect or polish** within the slice: apply now;
   - **change of a rule**: edit the spec in the same commit as the code and
     list the changed IDs;
   - **new scope**: one line in the roadmap's "Next", not applied here;
   - **answer to an `[ASSUMED]`**: keep the decision, or change it like a
     defect.
   Ask only when a note can be read in two very different ways.
3. Apply the batch: directly, or one agent per area when large, in parallel
   when areas do not overlap. No new task IDs.
4. Run the gate for the touched areas. Walk the touched demo steps again in
   the running system.
5. Commit (`Refs: S<n>`), push per autonomy, and record the round in the
   slice file.
6. Reply in the conversation language: each note and what was done, the demo
   steps to look at again, and what moved to the roadmap. Ask for acceptance
   (then `/spekko:close`) or further notes.
