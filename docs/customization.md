# Customization

Everything a project adapts is in its own `spekko/` folder. The plugin is the
same for every project and updates without touching project files. You can edit
these files or just ask Spekko to change them.

## Configuration

`spekko/config.yaml` is shared by the team. `spekko/config.local.yaml` is yours,
is not committed, and wins.

The three settings that matter most:

| Key | Purpose |
|---|---|
| `mode` | `result` or `code` ([reference](../reference/modes.md)); usually in `config.local.yaml` |
| `critical_areas` | work that gets written rules, tests before the code and the closest review |
| `protected_paths` | never read or written by the agent; enforced by the guard hook |

The rest is detected by `/spekko:init` and rarely changes:

| Key | Purpose |
|---|---|
| `packs` | optional modules: `ai`, `security`, `data`, `delivery` ([reference](../reference/packs/)) |
| `language.conversation`, `language.artifacts` | the language of replies, and of what is written into the repository |
| `commands.test`, `typecheck`, `lint`, `migrations` | the fast gate, before every commit: only the tests of what changed, and all of them before the last commit of a delivery |
| `commands.test_full`, `e2e`, `eval`, `audit`, `build`, `smoke` | the slow gate, after the review; `test_full` is the whole suite, when it does not fit in `test`, and is left to the CI when it runs there |
| `commands.run` | how to start the system for the demo |
| `demo` | `kind` (`ui`, `api`, `cli`, `library`, `service`, `model`), the URL, the screen widths, and `extra_checks`: commands or skills to run as well |
| `areas` | paths and the agent that changes them, for work in several areas at once |
| `git.main_branch`, `git.ai_attribution` | the protected branch; whether commits mention AI |
| `limits` | minutes for the fast gate, attempts to fix a gate, rounds of notes, reviewable lines in one delivery and the files left out of that count |
| `evals`, `tracked` | `ai` pack: evaluations, and the datasets and prompts whose change is a change of behavior |
| `existing_spec` | a spec from before Spekko, and its document of manual checks: `spekko-lint` lists the rules that nothing tests |
| `spekko_version` | the version that set up or last upgraded the project, with `+unreleased` when it came from a copy with changes not released yet |

Keep lists in the `- item` form: the guard hook reads them line by line.

A protected path is a file (`.env`), a folder (`data/` or `data/**`) or a name
with `*` (`*.pem`, `keys/*.key`), at any depth. The ones in `config.local.yaml`
add to the shared ones.

The guard finds the projects of a call by the folder each command runs in and by
the paths it names, so it also works in a session opened in another folder. When
the folder is in a variable, it takes any project of the call as the one. It
reads commands as text: a search that starts above a protected folder, or names
it without a slash, is not caught, nor is what a script file does. Keep real
secrets outside the project when you can.

## Constitution

`spekko/constitution.md` holds what never changes without you: the stack, the
rules every change respects, what each critical area must guarantee, and the
approved dependencies. Work that would break a rule stops and asks.

It is also the place to ask for more care than the default, for example "Every
change to the billing screen is critical" or "Two people approve a change of the
public API".

## Standards

`spekko/standards/code.md` starts from Spekko's template, adapted to the stack
and to the conventions the project already has. Edit it freely: the agents read
the project's copy.

## Agents per area

The generic `implementer` works in any stack. When two areas have different
stacks and strong conventions, add an agent in `.claude/agents/<area>-dev.md`
and name it in the config:

```yaml
areas:
  web:
    paths: [src/web/, public/]
    agent: web-dev
  api:
    paths: [src/api/, db/migrations/]
    agent: spekko:implementer
```

## Teams

- The mode is personal, so each person keeps their own.
- In `result` mode, accepting a demo merges it. In a shared project, protect the
  main branch at the host: Spekko waits for the checks and tells the person who
  must approve.
- `CLAUDE.local.md` holds anything else Claude should know about how you work.
  Before suggesting `/clear`, Spekko offers to write there what you said about it
  in the conversation.
