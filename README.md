# <img src="assets/logo-title.png" alt="" width="32" align="top"> Spekko

[![Checks](https://github.com/ytosati/Spekko/actions/workflows/checks.yml/badge.svg)](https://github.com/ytosati/Spekko/actions/workflows/checks.yml)
[![MIT license](https://img.shields.io/badge/license-MIT-blue.svg)](LICENSE)
[![Documentação em português](https://img.shields.io/badge/docs-português-green.svg)](docs/pt-BR/README.md)

**Spekko is a Spec-driven AI development kit for Claude Code.**
Small vertical slices, living specs, and an AI that works fast where it is
safe and asks where it matters.

[Quick start](#quick-start) · [Examples](docs/examples.md) ·
[The method](docs/methodology.md) · [Customization](docs/customization.md) ·
[Português](docs/pt-BR/README.md)

## Why Spekko

Asking an AI to "build the app" gives fast code that drifts from what was
meant. Writing every spec up front brings back the waterfall. Spekko sits in
between:

- **One slice at a time.** Each slice is the smallest change a person can see
  working: a screen, an endpoint, a better model. It is specified, built,
  demonstrated and merged before the next one starts.
- **Specs that stay true.** Rules and acceptance criteria have stable IDs
  (`AUTH-R3`, `AUTH-AC7`). Tests cite them, and every slice reconciles the specs
  with what was really built.
- **Two decisions per slice are yours.** You approve the plan (G1) and you
  accept the demo (G2). Tests, type checks, a structural check, an automatic
  review and a guard hook cover the rest.
- **It fits the project.** Use it for a weekend experiment or for commercial
  software, in a simplified or a complete version, on a new repository or on years of existing code, and decide how
  much the AI may do on its own.

## Quick start

You need [Claude Code](https://code.claude.com) and Git.

**1. Install the plugin**

```
claude plugin marketplace add ytosati/Spekko
claude plugin install spekko@spekko
```

`/spekko:init` turns the plugin on for the project in `.claude/settings.json`,
with automatic updates. Each person who works on the project installs it once
with the two commands above.

**Updating.** Claude Code installs a new Spekko when the version in
`.claude-plugin/plugin.json` changes. Projects set up by `/spekko:init` turn
on automatic updates for the marketplace: a session checks for one after its
first message. By hand, in a terminal:

```
claude plugin marketplace update spekko
claude plugin update spekko@spekko
```

or, in a session, `/plugin` → Marketplaces → spekko → Update marketplace. Run
`/reload-plugins` (or open a new session) to load it, then
`/spekko:init upgrade` in each project: it lists what changed since the
version in the project's `spekko_version`, refreshes its copy of
`spekko-lint.sh`, adds new config keys and records the new version.

**2. Set up a project.** Run this inside a Git repository, new or existing
(GitHub is optional: without it, Spekko works locally):

```
/spekko:init
```

Spekko looks at the repository first, then asks a few questions, each with a
recommended answer and a plain explanation of every option: the preset
(personal, product or commercial), the critical areas and, for a new project,
the goal in two sentences. It writes a `spekko/` folder and commits it on its
own branch.

> **Want to focus on the result?** Choose the **simplified** version during
> setup: one or two questions, then a conversation about what the product
> does, in everyday words, with every command ready to copy. Keep Git, code
> or the advanced options in full if you want them.
>
> **New to Spekko?** Say yes to the **tutorial** during setup. Every command
> then explains where you are in the loop, what just happened, what to look
> at, and the next command, until your first slice is done.

**3. Ship your first slice**

```
/spekko:shape a user can sign up and sign in
```

You get a one-page plan: the goal, the demo, the rules it adds, the risks and
a short task list. Approve it, or correct it, and then:

```
/spekko:build
```

The agent builds the tasks (with a commit and the tests for each), reviews the
slice, runs the demo itself, and hands you a demo guide. Try it. Send notes
with `/spekko:adjust <notes>`, or accept it, and then:

```
/spekko:close
```

The specs and the roadmap are updated, the pull request is opened, and the
next slice is proposed. Merge it, and run `/spekko:shape` again.

> Not sure what to do next? `/spekko:status` says where things stand and
> gives the next command. You can also just ask by name: in a project with
> Spekko, the main agent is **Spekko**, so "Spekko, what's next?" works.

Slices add up to **milestones**: optional goals with an exit criterion, such
as "every saved card shows art made for it". `/spekko:status` shows how far
along the active one is, and the slice that reaches it closes with a demo of
the whole milestone.

**See it in real projects:** [Examples](docs/examples.md) walks through a
study project with RAG, a commercial SaaS, a legacy API, and an ML feature
added to an existing app.

## How it works

```
          Shape ──G1──▶ Build ──▶ Prove ──G2──▶ Close
            ▲                                     │
            └──────── learnings, spec, roadmap ◀──┘
```

| Step | What happens | You |
|---|---|---|
| **Shape** | goal, demo, spec changes, risks and tasks for the next slice | approve the plan (G1) |
| **Build** | tasks in parallel lanes, tests first in critical areas, a commit per task, one automatic review | nothing, unless the agent asks |
| **Prove** | the agent starts the system, walks the demo, and writes you a guide | try it and accept, or send notes (G2) |
| **Close** | specs reconciled, decisions recorded, roadmap updated, pull request opened | merge it |

Small fixes skip the loop: `/spekko:quick <the fix>` checks the spec, adds a
failing test, fixes it, and opens a pull request.

The reasons behind each choice, and what Spekko takes from OpenSpec, GitHub
Spec Kit, the BMad Method and GAAI, are in [the method](docs/methodology.md).

## Made for your kind of project

`/spekko:init` proposes a **preset** from what it finds in the repository:

| Preset | For | In short |
|---|---|---|
| `personal` | something for yourself, learning, small tools | the lightest process: agree on a short plan, try the result; each demo explains how it works; optionally on autopilot (`pilot`) |
| `product` | products under active development | balanced process, the AI follows its recommendations and asks about the important choices, CI offered |
| `commercial` | software with users, data and deploys | strict checks, commits without pushing, security, data and delivery packs, CI written |

**Packs** add what only some projects need, and cost nothing when left out:

| Pack | Adds |
|---|---|
| `ai` | metric acceptance criteria (`metric recall >= 0.85 on eval "val-2025"`), an evaluation gate, a demo with metrics before and after, versioned datasets and prompts |
| `security` | threats as acceptance criteria, dependency and secret audits, a security review checklist |
| `data` | a migration with every model change, expand and contract, upgrade tests |
| `delivery` | CI with fast and slow gates, build and smoke tests, rollback notes |

## You decide how much the AI does

Three independent settings in `spekko/config.yaml`:

| Setting | Question it answers | Values |
|---|---|---|
| `profile` | How much process and checking per slice? | `lite`, `standard`, `strict` |
| `control.level` | How much does the AI decide on its own? | `guided`, `recommended`, `auto`, `pilot` |
| `git.autonomy` | What may it do in Git without asking? | `push`, `commit`, `ask` |

Change the control level for a single run with a flag:

```
/spekko:shape --guided     # ask about every choice this time
/spekko:shape --auto       # approve the plan and go straight into the build
/spekko:shape --pilot      # slice after slice; stop only for business decisions
```

Personal preferences go in `spekko/config.local.yaml`, which is not committed.
Every key is in [Customization](docs/customization.md).

## Commands

| Command | Use it to |
|---|---|
| `/spekko:init` | set up Spekko in a project, or `upgrade` it to a new version |
| `/spekko:map` | map an existing code base, or one area of it |
| `/spekko:shape` | plan the next slice |
| `/spekko:build` | build, review and demonstrate the slice |
| `/spekko:adjust` | apply your notes on the demo in one batch |
| `/spekko:close` | finish the slice and open the pull request |
| `/spekko:quick` | make a small fix or change outside the loop |
| `/spekko:status` | see where things stand and the next step |
| `/spekko:spec` | change a rule across capabilities, or split a large spec |
| `/spekko:trace` | see which rules have tests, and which tests have no rule |
| `/spekko:explain` | have a diff, a task or a slice explained |
| `/spekko:sweep` | look for leaked secrets and weak spots in critical areas |
| `/spekko:commit` | make a commit by hand, following the project's standards |

<details>
<summary><strong>The agents behind the commands</strong></summary>

| Agent | Role |
|---|---|
| `implementer` | builds the tasks of one lane, code and tests together |
| `qa` | writes tests from the spec before the code, and characterization tests of legacy behavior |
| `reviewer` | reviews a task or a slice by risk; points out, does not fix |
| `spec-reviewer` | finds ambiguity, contradictions and untestable rules in a spec change |
| `architect` | designs the expensive decisions of a slice, with alternatives |
| `mapper` | reads existing code and reports how it works today |
| `docs-writer` | writes user and contributor documentation, every claim checked |

`/spekko:init` can also create one agent per code area (for example
`backend-dev`, `frontend-dev`) with the project's stack conventions.

</details>

<details>
<summary><strong>What Spekko adds to a project</strong></summary>

```
spekko/
  config.yaml        profile, packs, control, commands, areas, git, limits
  constitution.md    non-negotiable rules and the stack
  product.md         goal, scope and capabilities
  context.md         the existing system (brownfield)
  roadmap.md         Milestones / Now / Next / Later / Done
  decisions.md       why protections and conventions exist
  standards/         code and git standards
  specs/             one spec per capability
  slices/            one file per slice
  bin/               spekko-lint.sh, the structural check
```

Plus a short block in `CLAUDE.md`, permissions in `.claude/settings.json`, and,
depending on the preset, area agents and a CI workflow.

</details>

## Safe by default

- **Guard hook.** In projects that use Spekko, a hook checks every shell and
  file tool call. It blocks commits, merges and pushes on the main branch,
  force-pushes, destructive Git and shell commands, and any access to the
  protected paths in the config (`.env`, keys, raw data).
- **Merging is yours.** The agent finishes a slice with a pull request. Only
  your merge makes it done.
- **Structural check.** `spekko-lint` finds duplicate, undefined or removed
  spec IDs, malformed metric criteria and open decisions in approved slices,
  in seconds, at Close and in CI.

## Learn more

| Guide | What is in it |
|---|---|
| [Examples](docs/examples.md) | quick start and full walkthroughs for new and existing projects |
| [Getting started](docs/getting-started.md) | the first slices step by step, and daily use |
| [The method](docs/methodology.md) | principles, the loop, gates, lanes, and why it is not a waterfall |
| [Customization](docs/customization.md) | every setting, and suggested combinations per kind of project |
| [Guia em português](docs/pt-BR/README.md) | the method and the guides in Portuguese |

<details>
<summary><strong>Contributing and repository layout</strong></summary>

| Path | Contents |
|---|---|
| `.claude-plugin/` | plugin and marketplace manifests |
| `skills/` | the skills (`/spekko:*`) |
| `agents/` | the agents |
| `hooks/` | the guard hook |
| `bin/` | `spekko-lint.sh`, the structural check |
| `reference/` | rules the skills follow: profiles, control levels, formats, git, operating rules, packs, presets |
| `templates/` | files `/spekko:init` writes into a project |
| `docs/` | the method and guides |
| `tests/` | tests of the guard hook and of the lint script |
| `assets/` | the logo |

Contributor rules are in [CLAUDE.md](CLAUDE.md). Before a commit, run
`bash tests/guard_test.sh`, `bash tests/lint_test.sh` and
`claude plugin validate .`.

</details>

## License

[MIT](LICENSE)
