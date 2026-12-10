# Control levels

The control level decides how much the maintainer is asked and how much the
agent decides on its own. It is independent of the profile (how much process
and verification) and of `git.autonomy` (what the agent does in Git without
asking).

## Where it is set

In order of precedence, the first one found wins:

1. A flag in the skill's arguments: `--guided`, `--recommended` or `--auto`
   (for example `/spekko:build --guided`). It applies to that run only.
2. `control.level` in `spekko/config.local.yaml` (personal, not committed).
3. `control.level` in `spekko/config.yaml` (the project default).
4. `recommended`.

## Levels

| Situation | guided | recommended | auto |
|---|---|---|---|
| Ambiguity or design choice inside the slice | asks, with options and the recommendation first | takes the recommendation, logs it as `[ASSUMED]` | takes the recommendation, logs it as `[ASSUMED]` |
| Gate G1 (shape) | waits; each expensive decision is a question | waits | shows the shape and continues |
| Between lanes of the build | checkpoint: shows what each lane did and waits | no stop | no stop |
| Review findings of medium severity | asks: fix now or roadmap | small ones fixed, the rest listed for G2 | small ones fixed, the rest to the roadmap |
| Gate G2 (demo) | waits | waits | does not wait: closes the slice and opens the pull request, which carries the demo guide; notes come later through `/spekko:adjust` |
| Chaining | each skill ends and suggests the next | each skill ends at its gate | shape continues into build, build into close |

In every level, questions are batched: one round with up to four questions,
never one question per message.

## Choosing a level

| Level | In plain words | Choose it when |
|---|---|---|
| `guided` | You see and decide every choice, and the agent pauses between lanes to show what it did. | your first slices, learning how the agent works, a risky change |
| `recommended` | The agent decides small things by its own recommendation and marks them `[ASSUMED]`; it stops for your approval of the plan (G1) and of the demo (G2). | most work; the default |
| `auto` | The agent runs shape, build and close in one go; the demo guide arrives in the pull request, and your notes come afterwards. | routine slices, study projects, an area you trust the agent with |

Any level can be used for a single run with a flag, so the project default
can stay `recommended`.

## Always asked

Whatever the level, the agent stops and asks for the hard stops of the
operating rules: a constitution rule at stake, a blocking `[DECIDE]`, an
irreversible action or one outside the slice branch, and a gate that still
fails after `limits.fix_rounds` attempts. Merging into the main branch is never
done by the agent.

## Asking about specific kinds of decision

`control.ask_on` lists kinds of decision that are always asked, even at
`recommended` or `auto`:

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

At `guided`, every kind is asked, so `ask_on` has no effect. At `recommended`
and `auto`, a paid evaluation runs without asking unless `paid-eval` is in the
list: keep it there unless the cost is known and accepted.
