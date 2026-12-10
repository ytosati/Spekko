# Presets

A preset is a starting combination of settings that `/spekko:init` proposes.
Every value can be changed afterwards in `spekko/config.yaml`; packs detected in
the project are added to any preset.

| Preset | For | profile | control | autonomy | packs | Also |
|---|---|---|---|---|---|---|
| `study` | learning, experiments, personal projects | `lite` | `auto` | `push` | as detected | `prove.explain: true`; no CI, no area agents, no `decisions.md` until the first decision |
| `product` | products under active development | `standard` | `recommended` | `push` | as detected | CI offered |
| `commercial` | professional software with users, data and deploys | `strict` | `recommended` | `commit` | `security`, `data`, `delivery`, plus detected | CI written; branch protection recommended; `paid-eval`, `deploy` and `destructive-migration` in `control.ask_on` |

## How init proposes one

- `commercial` when the project has two or more of: authentication or
  payments, a database with migrations, containers or deploy workflows.
- `study` when the repository is small and has no CI, no deploy files and no
  database, or when the maintainer says it is for learning.
- `product` otherwise.

## `prove.explain`

With `prove.explain: true`, the demo guide adds a short "How it works"
section: the path a request or an input takes through the code, the concepts
the slice used (for example a retrieval step, an evaluation metric, a
migration), and where to read more in the code. It costs a few lines per
slice and is meant for projects whose goal includes learning.
