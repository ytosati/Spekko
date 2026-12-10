# Presets

A preset is a starting combination of settings that `/spekko:init` proposes.
Every value can be changed afterwards in `spekko/config.yaml`; packs detected in
the project are added to any preset.

| Preset | For | profile | control | autonomy | packs | Also |
|---|---|---|---|---|---|---|
| `personal` | personal projects, learning, small tools | `lite` | `recommended`, or `pilot` when chosen at setup | `push` | as detected | `prove.explain: true`; no CI, no area agents, no `decisions.md` until the first decision; with `pilot` and no remote, `git.merge: agent-local` |
| `product` | products under active development | `standard` | `recommended` | `push` | as detected | CI offered |
| `commercial` | professional software with users, data and deploys | `strict` | `recommended` | `commit` | `security`, `data`, `delivery`, plus detected | CI written; branch protection recommended; `paid-eval`, `deploy` and `destructive-migration` in `control.ask_on` |

## How init proposes one

- `commercial` when the project has two or more of: authentication or
  payments, a database with migrations, containers or deploy workflows.
- `personal` when the repository is small and has no CI, no deploy files and
  no database, when the maintainer says it is for themselves or for
  learning, or when they choose the simplified experience.
- `product` otherwise.

## With the simplified experience

`personal` and the simplified experience ([`experience.md`](experience.md))
fit together: someone who has never worked on a software project can build
something small, and it is still far safer than asking an AI for code and
hoping it works: there is always a short plan to agree on, tests that check
the result, a demo to try, and a history in Git to go back to. Each works
without the other.

## `prove.explain`

With `prove.explain: true`, the demo guide adds a short "How it works"
section: the path a request or an input takes through the code, the concepts
the slice used (for example a retrieval step, an evaluation metric, a
migration), and where to read more in the code. It costs a few lines per
slice and is meant for projects whose goal includes learning.

## Choosing a preset

`/spekko:init` shows this table before it asks, so the choice is clear to
someone new to Spekko.

| Preset | In plain words | Choose it when | Not when |
|---|---|---|---|
| `personal` | The lightest way to work: you agree on a short plan, the agent builds it, and you try the result before it is kept. Each demo explains how it works. | something for yourself: a small tool, a game, a site, a course project, an experiment | other people depend on it, or it holds real users' data |
| `product` | Balanced: the agent follows its own recommendations, stops for your approval of each plan and each demo, and writes tests first in critical areas. | a product under development, alone or in a team | you only want to learn (it is more than you need), or it handles payments or personal data in production |
| `commercial` | Strict: more checks per slice, security, data and delivery rules, CI required, and the agent commits but asks before each push. | software with users, payments, personal data, deploys or contracts | an early prototype (it slows you down) |

A fourth answer, "custom", asks the profile, the control level and the Git
autonomy one by one, with the "Choosing" tables of
[`profiles.md`](profiles.md), [`control.md`](control.md) and [`git.md`](git.md).
