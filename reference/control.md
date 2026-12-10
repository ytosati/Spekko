# Control levels

The control level decides how much the maintainer is asked and how much the
agent decides on its own. It is independent of the profile (how much process
and verification) and of `git.autonomy` (what the agent does in Git without
asking).

## Where it is set

In order of precedence, the first one found wins:

1. A flag in the skill's arguments: `--guided`, `--recommended`, `--auto` or
   `--pilot` (for example `/spekko:build --guided`). It applies to that run,
   and to the skills it chains into.
2. `control.level` in `spekko/config.local.yaml` (personal, not committed).
3. `control.level` in `spekko/config.yaml` (the project default).
4. `recommended`.

## Levels

| Situation | guided | recommended | auto | pilot |
|---|---|---|---|---|
| Ambiguity or design choice inside the slice | asks, with options and the recommendation first | takes the recommendation, logs it as `[ASSUMED]` | takes the recommendation, logs it as `[ASSUMED]` | technical: takes the recommendation (`[ASSUMED:technical]`); business: asks |
| Gate G1 (shape) | waits; each expensive decision is a question | waits | shows the shape and continues | shows the shape and continues |
| Between lanes of the build | checkpoint: shows what each lane did and waits | no stop | no stop | no stop |
| Review findings of medium severity | asks: fix now or roadmap | small ones fixed, the rest listed for G2 | small ones fixed, the rest to the roadmap | small ones fixed, the rest to the roadmap |
| Gate G2 (demo) | waits | waits | does not wait: the demo guide goes into the close report; notes come later through `/spekko:adjust` | does not wait, as `auto` |
| Chaining | each skill ends and suggests the next | each skill ends at its gate | shape into build, build into close; stops after the close | shape into build into close, then the next route item, until the milestone's exit is met (see "Pilot") |

In every level, questions are batched: one round with up to four questions,
never one question per message.

## Choosing a level

| Level | In plain words | Choose it when |
|---|---|---|
| `guided` | You see and decide every choice, and the agent pauses between lanes to show what it did. | your first slices, learning how the agent works, a risky change |
| `recommended` | The agent decides small things by its own recommendation and marks them `[ASSUMED]`; it stops for your approval of the plan (G1) and of the demo (G2). | most work; the default |
| `auto` | The agent runs shape, build and close of one slice in one go; the demo guide arrives in the pull request (or the local hand-off), and your notes come afterwards. | routine slices, an area you trust the agent with |
| `pilot` | The agent goes on slice after slice and stops only for business decisions; you review everything at once at the end of the milestone. | personal projects, a milestone whose rules are already clear |

Any level can be used for a single run with a flag, so the project default
can stay `recommended`.

## Always asked

Whatever the level, the agent stops and asks for the hard stops of the
operating rules: a constitution rule at stake, a blocking `[DECIDE]`, an
irreversible action or one outside the slice branch, and a gate that still
fails after `limits.fix_rounds` attempts. Merging into the main branch is never
done by the agent, except at `pilot` with `git.merge: agent-local` in a
project without a remote (the git reference).

## Chaining

`/spekko:shape`, `/spekko:build`, `/spekko:close` and `/spekko:adjust` can be
started by the maintainer or by the previous skill of the loop. Each starts
with this check: when the maintainer did not type the command or ask for this
step in their latest message, the skill was chained, and it goes on only when
the resolved level chains into it (`auto` or `pilot`, from the table above).
Otherwise it stops and shows the command to run. A chained skill receives
the resolved level as a flag (`--auto`, `--pilot`), so the whole chain runs at
the same level.

## Pilot

At `pilot` the agent runs the loop on its own and stops only at business
points.

- **It stops** for one round of up to four questions when:
  - a rule or acceptance criterion is not settled by `product.md` and the
    specs: what the system does, for whom, in what order, with what limit
    (a `[DECIDE:business]`, formats: markers);
  - the scope changes: taking something out of the milestone, a slice
    outside the route, an exit criterion that cannot be met;
  - a hard stop of the operating rules is reached;
  - a kind in `control.ask_on` comes up (`new-dependency` included).
  After the answers, it goes on from where it stopped.
- **It does not stop** for technical points: a library already approved, the
  file layout, names, the internal schema, the environment, the order of the
  tasks. They are logged as `[ASSUMED:technical]` and the work goes on.
- **The demo does not wait.** The demo guide and every `[ASSUMED]` go into
  the close report: the pull request body, or the local hand-off without a
  remote. Notes come later through `/spekko:adjust`.
- **Between slices.** After the close, with `git.merge: agent-local` and no
  remote, the close merges the slice and shapes the next open route item.
  With a remote, the merge stays the maintainer's: the pilot stops after the
  close with the pull request link and resumes with `/spekko:shape --pilot`.
- **One report** when the milestone's exit is met or at a business stop:
  the slices closed, the milestone demo, every assumption in a table to
  answer with keep or change, and the open questions.
- **Permissions.** The pilot runs the cycle's commands without asking only
  when the project's `.claude/settings.json` allows them (`/spekko:init`
  writes them; `/spekko:init upgrade` adds what is missing). Creating and
  editing files without a confirmation each time is Claude Code's own
  permission mode, which the maintainer turns on if they want it; Spekko
  never changes the permission mode.

## Asking about specific kinds of decision

`control.ask_on` lists kinds of decision that are always asked, even at
`recommended`, `auto` or `pilot`:

| Kind | Meaning |
|---|---|
| `new-dependency` | adding a runtime or development dependency |
| `spec-rule-change` | changing or removing an existing rule (adding new rules in the slice's delta is not included) |
| `expensive-decision` | data model, stored formats, public contracts, protocols |
| `critical-area` | any design choice inside a critical area |
| `ui-direction` | visual direction of new screens |
| `scope-split` | splitting a slice or moving tasks to the roadmap (past the size budget in the build, also asked at `recommended`) |
| `paid-eval` | running an evaluation that calls a paid provider (ai pack) |
| `tracked-artifact` | changing a tracked dataset or prompt file (ai pack) |
| `destructive-migration` | dropping or renaming tables or columns, or rewriting existing data (data pack) |
| `deploy` | deploying to any environment other than production; production is never deployed by the agent (delivery pack) |

At `guided`, every kind is asked, so `ask_on` has no effect. At `recommended`,
`auto` and `pilot`, a paid evaluation runs without asking unless `paid-eval` is in the
list: keep it there unless the cost is known and accepted.
