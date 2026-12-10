# Customization

Everything a project adapts lives in its own `spekko/` folder. The plugin is
the same for every project and updates without touching project files.

## Configuration

`spekko/config.yaml` is shared by the team. `spekko/config.local.yaml` is
personal and not committed; any key set there wins.

| Key | Purpose |
|---|---|
| `profile` | `lite`, `standard` or `strict` ([reference](../reference/profiles.md)) |
| `spekko_version` | the plugin version that set up or last upgraded the project; `/spekko:init upgrade` reads it to list what changed since, and updates it |
| `project.preset` | the starting point `/spekko:init` used: `personal`, `product` or `commercial` ([reference](../reference/presets.md)); the values below rule |
| `packs` | optional modules: `ai`, `security`, `data`, `delivery` ([reference](../reference/packs/)) |
| `control.level` | `guided`, `recommended`, `auto` or `pilot` ([reference](../reference/control.md)) |
| `experience.version`, `experience.keep` | `complete` or `simplified`, and the parts a simplified version keeps in full (`git`, `code`, `advanced`); personal, in `config.local.yaml` ([reference](../reference/experience.md)) |
| `control.ask_on` | kinds of decision always asked, whatever the level |
| `language.conversation` | language of replies and reports |
| `language.artifacts` | language of everything written into the repository; section headings, labels, statuses and markers stay in English ([reference](../reference/formats.md#fixed-markers)) |
| `commands.*` | fast gate (test, type-check, lint, migrations, before every commit), slow gate (e2e, eval, audit, build, smoke, at Prove and Close) and the run command of the demo |
| `demo` | how the demo is walked: `ui`, `api`, `cli`, `library`, `service` or `model`, the URL and the viewport widths |
| `evals`, `tracked` | ai pack: where evaluations live, the report they write, and the datasets and prompts whose change is a change of behavior |
| `areas` | paths per area and the agent that changes them; lanes run in parallel when paths do not overlap |
| `critical_areas` | areas that get tests first and their own review |
| `protected_paths` | never read or written by the agent; enforced by the guard hook |
| `git.*` | main branch, slice branch pattern, autonomy, who merges a closed slice (`merge`: `maintainer`, or `agent-local` for the pilot in a project without a remote; [reference](../reference/git.md#merge-by-the-agent)), AI attribution |
| `limits.*` | fix rounds, evaluation rounds, adjustment rounds, tasks per slice, reviewable lines per slice (`slice_max_changed_lines`) and the files left out of that count (`size_exclude`), lines per spec |
| `prove.extra_checks` | extra commands or skills run at the Prove step |
| `prove.explain` | the demo guide explains how each slice works, for learning |
| `tutorial` | set in `config.local.yaml`: every skill explains what it does and leads to the next step ([reference](../reference/tutorial.md)) |

Keep lists in the `- item` form: the guard hook reads `protected_paths` line by
line.

## Choosing the settings

Each setting's options are explained in plain words, with when to choose
them, in the "Choosing" tables of [presets](../reference/presets.md),
[profiles](../reference/profiles.md), [control levels](../reference/control.md)
and [Git autonomy](../reference/git.md). `/spekko:init` shows them before it
asks.

Presets give these as a starting point; the table adds the common cases.

| Project | profile | control | autonomy |
|---|---|---|---|
| personal project, course, small tool (`personal` preset, `prove.explain: true`; pairs well with the simplified experience) | `lite` | `recommended` | `push` |
| personal project on autopilot: the agent goes along the milestone and asks only business questions (`git.merge: agent-local` without a remote) | `lite` | `pilot` | `push` |
| prototype, spike, hackathon | `lite` | `auto` | `push` |
| AI/ML project (models, LLM apps, RAG, agents): add the `ai` pack, `demo.kind: model` when the model is the product, and `paid-eval` in `control.ask_on` | `standard` | `recommended` | `push` |
| product under active development | `standard` | `recommended` | `push` |
| a new team member, or an unfamiliar code base | `standard` | `guided` | `commit` |
| commercial full-stack software with users, a database and deploys (`commercial` preset: `security`, `data`, `delivery` packs) | `strict` | `recommended` | `commit` |
| payments, health, security-sensitive systems | `strict` | `guided` or `recommended` | `commit` |

## Constitution

`spekko/constitution.md` holds what never changes without the maintainer: the
stack already decided, the non-negotiable rules, what each critical area must
always prove, and the approved dependencies. A slice that would break one of
these rules stops and asks, whatever the control level.

The "Profile overrides" section changes single lines of the profile, for
example "Review per task in every area" on a `standard` project.

## Standards

`spekko/standards/code.md` and `spekko/standards/git.md` start from Spekko's
templates and are adapted by `/spekko:init` to the stack and to conventions
already in the project. Edit them freely: the agents read the project's copy.

## Areas

An area is a part of the code that one agent changes. Each has the paths it
owns and its agent; the build runs the lanes of areas whose paths do not
overlap in parallel:

```yaml
areas:
  web:
    paths: [src/web/, public/]
    agent: web-dev               # a project agent in .claude/agents/
  api:
    paths: [src/api/, db/migrations/]
    agent: spekko:implementer    # the generic agent
```

A small project can have a single area. `critical_areas` is separate: it
names the kinds of work that get tests first and their own review
(authentication, payments, personal data...), wherever they are in the code.

## Project agents

The generic `implementer` works in any stack. For stacks with strong
conventions, add an agent per area in `.claude/agents/<area>-dev.md` (the init
skill offers this) and set the area's `agent:` in the config. A project agent
can carry stack rules the generic one does not know (patterns, folder
ownership, the model to use).

## Extra checks at the Prove step

`prove.extra_checks` runs after the demo is walked, for example a design
audit skill, an accessibility checker or a load test command. Put personal
ones in `config.local.yaml` so they do not apply to the whole team.

## Working without GitHub

A remote is optional. Without one, Spekko commits locally, skips pushes and
pull requests, and when a slice is closed gives you the two commands that
merge it, ready to copy. Add a remote later (`git remote add origin <url>`,
then `git push -u origin main`) and pull requests are used from then on.
Details: [`reference/git.md`](../reference/git.md#without-a-remote).

## Personal preferences

Keep them out of the repository:

- `spekko/config.local.yaml`: conversation language, control level, extra
  checks, tutorial mode;
- `CLAUDE.local.md`: anything else Claude should know about how you work.
