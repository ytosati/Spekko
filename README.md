# Spekko

Spec-driven development without the waterfall, for Claude Code.

Spekko keeps the specification as the source of truth while delivering in
short vertical slices. Each slice shapes only the behavior it needs, builds it
across every layer, proves it in the running system and feeds what it learned
back into the specs. It works on new projects and on existing code bases, and
adapts its process, the AI's autonomy and its Git permissions to each project.

> Documentação em português: [docs/pt-BR/README.md](docs/pt-BR/README.md)

## The loop

```
          Shape ──G1──▶ Build ──▶ Prove ──G2──▶ Close
            ▲                                     │
            └──────── learnings, spec, roadmap ◀──┘
```

| Step | What happens | Skill |
|---|---|---|
| Shape | goal, demo, spec delta, risks and a short task list for the next slice | `/spekko:shape` |
| **G1** | the maintainer approves the shape | |
| Build | lanes in parallel, tests first in critical areas, automatic gate and a commit per task, one automatic review | `/spekko:build` |
| Prove | the agent runs the demo itself and hands over a demo guide | `/spekko:build` |
| **G2** | the maintainer accepts the demo or sends notes | `/spekko:adjust` |
| Close | traceability, specs reconciled, decisions recorded, roadmap updated, pull request | `/spekko:close` |

Why it is fast and still reliable: reliability comes from automatic gates
(tests, type checks, a structural check, a guard hook, an automatic review,
CI), not from asking a person at every step. Read [the method](docs/methodology.md),
which also says what Spekko takes from OpenSpec, GitHub Spec Kit, the BMad
Method and GAAI.

## Install

Requires [Claude Code](https://code.claude.com) and Git (on Windows, Git for
Windows, which Claude Code already needs).

```
claude plugin marketplace add ytosati/Spekko
claude plugin install spekko@spekko
```

Then, in a project:

```
/spekko:init
```

To make the plugin available to everyone who works on the project, install it
with `--scope project` instead; the choice is recorded in the project's
`.claude/settings.json`.

## Skills

| Skill | Use |
|---|---|
| `/spekko:init` | set up Spekko in a project (greenfield or brownfield) |
| `/spekko:map` | map an existing code base, or write an as-is spec of one area |
| `/spekko:shape` | shape the next slice and stop at G1 |
| `/spekko:build` | build, review and prove the slice, and stop at G2 |
| `/spekko:adjust` | apply the notes from the demo as one batch |
| `/spekko:close` | close the slice, learn, and open the pull request |
| `/spekko:quick` | fast lane for small fixes and changes outside slices |
| `/spekko:spec` | write or change a spec outside the slice loop |
| `/spekko:status` | where things stand and the next action |
| `/spekko:trace` | rules → tests → code coverage, derived from the code |
| `/spekko:explain` | walk through a diff, a task or a slice |
| `/spekko:sweep` | security sweep for secrets and critical areas |
| `/spekko:commit` | a commit by hand, following the git standards |

## Agents

| Agent | Role |
|---|---|
| `implementer` | builds the tasks of one lane, code and tests together |
| `qa` | tests from the spec before the code, and characterization tests of legacy behavior |
| `reviewer` | risk-based review of a task or a slice; points out, does not fix |
| `spec-reviewer` | finds ambiguity, contradictions and untestable rules in a spec delta |
| `architect` | designs the expensive decisions of a slice, with alternatives |
| `mapper` | reads existing code and reports how it works today |
| `docs-writer` | user and contributor documentation, every claim verified |

`/spekko:init` can also generate one agent per code area (for example
`backend-dev`, `frontend-dev`) with the project's stack conventions.

## Adapting it

Three independent settings in `spekko/config.yaml`:

| Setting | Decides | Values |
|---|---|---|
| `profile` | process and verification per slice | `lite`, `standard`, `strict` |
| `control.level` | how much the AI decides on its own | `guided`, `recommended`, `auto` |
| `git.autonomy` | what the AI does in Git without asking | `push`, `commit`, `ask` |

The control level can also be changed for one run with a flag:
`/spekko:build --guided`, `/spekko:shape --auto`. Personal preferences go in
`spekko/config.local.yaml`, which is not committed.

What only some projects need comes in **packs**, enabled under `packs:`:

| Pack | For |
|---|---|
| `ai` | machine learning, LLM apps, RAG, agents: metric acceptance criteria (`metric recall >= 0.85 on eval "val-2025"`), a slow evaluation gate, a model demo with metrics before and after, traceable datasets and prompts |
| `security` | users, accounts, payments, personal data: threats as acceptance criteria, dependency and secret audits, a review checklist |
| `data` | databases: migrations with every model change, expand and contract, upgrade tests |
| `delivery` | services and containers: CI with fast and slow gates, build and smoke tests, releases and rollback |

`/spekko:init` proposes a preset as the starting point: `study` (learning and
experiments, with a demo guide that explains how each slice works), `product`,
or `commercial` (strict, with the security, data and delivery packs and CI).

More in [Getting started](docs/getting-started.md) and
[Customization](docs/customization.md).

## What it adds to a project

```
spekko/
  config.yaml        profile, control, commands, areas, git, limits
  constitution.md    non-negotiable rules and the stack
  product.md         goal, scope and capabilities
  context.md         the existing system (brownfield)
  roadmap.md         Now / Next / Later / Done
  decisions.md       why protections and conventions exist
  standards/         code and git standards
  specs/             one spec per capability
  slices/            one file per slice
```

Plus a short block in `CLAUDE.md`, permissions in `.claude/settings.json`, and,
optionally, area agents and a CI workflow.

## Safety

The plugin's guard hook runs before shell and file tools in projects that use
Spekko. It blocks commits, merges and pushes on the main branch, force-pushes,
destructive Git and shell commands, and any access to the protected paths
listed in the config. Two kinds of command may name a protected path because
they never show its content: a single hash-only command, and an exact
evaluation command from the config. Merging into the main branch is always a
person's action, and only the merge makes a slice done.

`spekko-lint` (copied into each project as `spekko/bin/spekko-lint.sh`) checks
the spec structure in seconds, at Close and in CI: duplicate or misplaced IDs,
citations of IDs that do not exist or were removed, malformed metric criteria,
and open decisions in slices already approved.

## Repository layout

| Path | Contents |
|---|---|
| `.claude-plugin/` | plugin and marketplace manifests |
| `skills/` | the skills (`/spekko:*`) |
| `agents/` | the agents |
| `hooks/` | the guard hook |
| `bin/` | `spekko-lint.sh`, the structural check |
| `reference/` | rules the skills follow: profiles, control levels, formats, git, operating rules, packs |
| `templates/` | files `/spekko:init` writes into a project |
| `docs/` | the method and guides |
| `tests/` | tests of the guard hook and of the lint script |

## License

[MIT](LICENSE)
