# Tutorial mode

An optional, personal mode for people new to Spekko: every skill explains
what it is doing while it works, and leads to the next step. It is on when
`tutorial: true` is set, usually in `spekko/config.local.yaml`, which is not
committed, so each person chooses for themselves. `/spekko:init` offers it.

## What it changes

- It adds explanations to the conversation, in the conversation language.
- It never changes what a skill does, asks, decides or writes, and nothing
  from it goes into the repository.
- The skill's own report comes first; the tutorial adds to it.
- To turn it off, set `tutorial: false`, or ask any skill to turn it off: it
  edits only that key.

## In every skill

1. **Start.** One line with the loop and the current step marked, for
   example `Shape ▸ G1 · Build · Prove · G2 · Close`, then at most two lines:
   what this skill does now, and when it will stop for the maintainer.
2. **Terms.** The first time a run uses a Spekko term (a rule or criterion
   ID, a lane, a gate, the fast or slow gate, `[DECIDE]`, `[ASSUMED]`,
   `[AS-IS]`, `closed`, `done`, a milestone, the size budget), explain it in a few words in parentheses,
   once per run.
3. **Questions and gates.** With each question, one line on why it is asked
   and what each answer leads to.
4. **End.** A "Tutorial" block of at most eight lines:
   - what happened, in two or three points;
   - where to look: the files to open and what to read in them;
   - next: the command to run and what it will do;
   - one tip from the list below that fits the moment, not repeated in the
     same session.

## By skill

| Skill | What the tutorial adds |
|---|---|
| `init` | A tour after the summary: each file created in one line; the two to read first (`product.md`, `constitution.md`); the loop as a small diagram. Then how to start, in this order: merge the setup (its pull request, or the hand-off commands) and check that `git status` shows nothing to commit, since shape needs a clean tree; the roadmap holds no tasks, since tasks are written by `/spekko:shape` for one slice at a time; the route of `M1` is the guide, its slices in order, each with what a person can do when it is done and the command that shapes it; the starting point is its first item, also first in "Next" (`S1 Walking skeleton`), so the next command is `/spekko:shape`, alone or with that item. Brownfield: `/spekko:map` first. |
| `map` | How to read `context.md`; what as-is means and why no full spec is written; how to pick the first change. |
| `shape` | How to read the slice file section by section; what to check at G1 (the demo, the spec delta, the `[DECIDE]` and `[ASSUMED]` lines, the tasks); how to correct the plan in plain words. |
| `build` | What happens while lanes run; how to follow the demo guide; how to answer an `[ASSUMED]` (keep or change); how to send notes in one batch with `/spekko:adjust`. |
| `adjust` | How the notes were classified, and why some went to the roadmap instead. |
| `close` | What reconciling the specs means; where the decisions went; what to check in the pull request; how the route changed and why; that only the merge makes the slice done, and what the next `/spekko:shape` will do. When a milestone is met, what its demo and retrospective are for. |
| `quick` | Why this change did not need a slice, and when one would. |
| `status` | What each line of the report means; how to read the route (done, current, open) and that it changes as slices close. |
| `spec`, `trace`, `explain`, `sweep`, `commit` | When this skill is the right tool, and what to do with its result. |

At control level `auto`, also explain that the skills chain (shape into build
into close) and that the demo guide arrives in the pull request or the local
hand-off.

At control level `pilot`, explain once, at the start of the chain: the agent
goes on slice after slice along the route and stops only for business
questions (what the system does, for whom, in what order, with what limit);
technical choices become `[ASSUMED:technical]`; everything is reviewed at
once in the report at the end of the milestone. Say that the pilot runs the
cycle's commands without asking only with the permissions `/spekko:init`
wrote, and that creating files without a confirmation each time is Claude
Code's own permission mode, which the maintainer can turn on; Spekko never
changes it. The init tour says the same when the pilot was chosen.

## Tips

Pick one when it fits the moment:

- `/spekko:status` says where things stand, the milestone's progress, and the
  next command.
- `--guided`, `--auto` or `--pilot` changes the control level for one run.
- `/spekko:quick` handles small fixes without a slice.
- `/spekko:explain S<n>` walks through what a slice changed.
- `/spekko:trace` shows which rules have tests.
- `spekko/config.local.yaml` holds personal preferences.
- `control.ask_on` makes the agent always ask about some kinds of decision.

## Ending

When the maintainer's first slice reaches `closed`, say once that they have
seen the whole loop, and offer to turn the tutorial off. Keep it on unless
they agree.
