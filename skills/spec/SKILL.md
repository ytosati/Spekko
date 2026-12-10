---
name: spec
description: Write or change a capability spec outside the slice loop - a new capability, a rule change that crosses several capabilities or slices, or a split of a spec that outgrew its size budget. Proposes the diff, reviews it, lists what it affects, and applies it after approval. Use when the maintainer asks to write, change or review a spec.
disable-model-invocation: true
argument-hint: "[capability, the change in free text, or split <file>]"
---

Handle a spec change: $ARGUMENTS. Follow
`${CLAUDE_PLUGIN_ROOT}/reference/operating-rules.md` and
`${CLAUDE_PLUGIN_ROOT}/reference/formats.md`.

Inside a slice, specs change directly in `/spekko:shape` and `/spekko:adjust`;
this skill is for changes that do not fit there.

1. Restate the change in one or two sentences. Ask only if it can be read in
   two very different ways.
2. Find what it touches: rules, acceptance criteria, other capabilities, open
   slices, and tests that cite the IDs (search the code for them).
3. Propose the exact diff: new, changed and removed lines. Behavior only, no
   solutions. Stable IDs: new items get new numbers; removed ones become
   `Removed.`.
4. Run `spekko:spec-reviewer` on the proposed text and fold in clear fixes.
5. Show the diff, the review findings, and the affected tests, slices and
   roadmap items. Wait for approval.
6. Apply the spec edit; when a spec passes `limits.spec_max_lines`, split it
   into a folder with one file per sub-capability. Add roadmap items for the
   work it creates (a closed slice is never reopened).
7. Commit (`docs(spec): ...`) on the current slice branch, or on
   `docs/<description>` from the updated main branch, and push per autonomy.
   Code and tests change in a slice or through `/spekko:quick`, not here.

If the change contradicts the constitution, stop and say which rule.

## Split mode (`split <file>`)

Moves a monolithic specification into one spec per capability:

1. Read the file's structure (headings and IDs) before its content. Propose
   the capabilities, their prefixes and which rules go to each, plus an old ID
   → new ID table. Wait for approval.
2. Write each `spekko/specs/<capability>.md` from the template, rules and
   criteria rewritten only as much as the new IDs need. Open questions follow
   their rules.
3. Record the ID table in `spekko/decisions.md` and fill the capability table
   of `spekko/product.md`. Milestones or phases of the original become roadmap
   milestones: the current one active, its open tasks as slice items in
   "Next", the rest one line each. Leave the original file in place, with a first line
   that points to `spekko/specs/`; removing it is the maintainer's decision.
4. Commit on `docs/split-spec` and report the tests that cite old IDs (from a
   search), to be updated when they are next touched.
