# <img src="assets/logo-title.png" alt="" width="32" align="top"> Spekko

[![Checks](https://github.com/ytosati/Spekko/actions/workflows/checks.yml/badge.svg)](https://github.com/ytosati/Spekko/actions/workflows/checks.yml)
[![MIT license](https://img.shields.io/badge/license-MIT-blue.svg)](LICENSE)
[![Documentação em português](https://img.shields.io/badge/docs-português-green.svg)](docs/pt-BR/README.md)

**Spekko is a method for building software with AI, as a Claude Code plugin.**
You ask in your own words. Small changes are simply done; the ones where a
mistake costs more get a short plan, tests, one deep review and a demo.

[Quick start](#quick-start) · [Examples](docs/examples.md) ·
[The method](docs/methodology.md) · [Customization](docs/customization.md) ·
[Português](docs/pt-BR/README.md)

## Why Spekko

Asking an AI for code is fast until a change breaks the last one, nobody knows
what was decided, and there is more code than anyone can read. Writing full
specs first makes every change slow. Spekko lets the risk of each request decide:

- **One way in.** Say what you want. Spekko chooses how much process it needs
  and tells you why in one line.
- **Small stays fast.** A small fix gets a test, the change and a save. No plan,
  no questions, no review.
- **You do not read everything.** One agent that did not build the change reads
  all of it, code and decisions, even the ones nobody recorded. You get at most
  three decisions to answer and three places worth reading.
- **What worked keeps working.** Tests run before every save, and in existing
  code today's behavior is pinned before it changes.
- **There is always a way back.** Each delivery is one merge, and undoing it is
  one request.

## Quick start

You need [Claude Code](https://code.claude.com) and Git.

**1. Install the plugin**, in a terminal:

```
claude plugin marketplace add ytosati/Spekko
claude plugin install spekko@spekko
```

**2. Set up a project**, new or existing, in a Claude Code session in its folder:

```
/spekko:init
```

At most three questions. GitHub is optional.

**3. Ask for something**

```
Spekko, let people reset their password
```

You get a plan of up to 15 lines. Say "ok", try the result when it is ready, and
say "looks good" to keep it.

## How it works

| Size | When | What happens | You |
|---|---|---|---|
| **small** | easy to undo, in one place | test, change, save | ask |
| **medium** | new behavior, or several places | plan, build, review, demo | approve the plan, accept the demo |
| **critical** | access, money, personal data, contracts, what cannot be undone | the same, with written rules and tests before the code | approve the plan, accept the demo |

**New project:** a short talk about what it is and for whom, then the thinnest
version that already runs. **Existing project:** a one-page map, then tests that
pin today's behavior where the change touches.

The reasons behind each choice are in [the method](docs/methodology.md).

## Two modes

| | `result` | `code` |
|---|---|---|
| For | someone who wants the product and does not work with the code | someone who develops and wants to steer |
| Decisions | by what they change for people: "anyone with the link will see the list" | with the alternative, the cost of changing later, and the lines |
| Git | out of sight: "looks good" saves, "go back" undoes | branches, commits and pull requests |
| Merging | accepting the demo merges it | always yours |

The guarantees are the same in both. The mode is personal and can be changed at
any time: "switch to code mode".

## Commands

Plain words are enough. The commands are there when you prefer them.

| Command | Use it to |
|---|---|
| `/spekko:do` | do, change, fix, adjust, continue or undo anything |
| `/spekko:status` | see where things stand and what comes next |
| `/spekko:map` | understand existing code, whole or one part |
| `/spekko:init` | set up a project, or `upgrade` it to a new version |

<details>
<summary><strong>The agents behind the commands</strong></summary>

| Agent | Role |
|---|---|
| `reviewer` | the one deep review: code and decisions, each finding confirmed |
| `qa` | writes the tests of critical rules before the code, and tests that pin existing behavior |
| `implementer` | builds one area when several are built at once |
| `mapper` | reads existing code and reports how it works today |

</details>

<details>
<summary><strong>What Spekko adds to a project</strong></summary>

```
spekko/
  config.yaml        mode, critical areas, commands, protected paths
  constitution.md    the stack and the rules every change respects
  product.md         goal, users, and the list of deliveries
  context.md         existing projects: a one-page map
  standards/code.md  code standards
  specs/             rules of the critical areas, from the first one
  decisions.md       choices costly to change, from the first one
  bin/               spekko-lint.sh, the check of the rules
```

Plus a short block in `CLAUDE.md` and permissions in `.claude/`.

</details>

<details>
<summary><strong>Packs, for what only some projects need</strong></summary>

`/spekko:init` turns on the ones it detects.

| Pack | Adds |
|---|---|
| `ai` | criteria that are metrics (`metric recall >= 0.85 on eval "val-2025"`), an evaluation gate, a demo with before and after |
| `security` | misuse turned into rules, dependency and secret audits, a security checklist in the review |
| `data` | a migration with every change of the model, upgrade tests |
| `delivery` | CI, build and smoke tests, a way to roll back |

</details>

<details>
<summary><strong>Updating</strong></summary>

Projects set up by `/spekko:init` update the plugin automatically. By hand, in a
terminal:

```
claude plugin marketplace update spekko
claude plugin update spekko@spekko
```

Then, in a new session, run `/spekko:init upgrade` in each project. It says what
changed and deletes nothing. Coming from a version with `/spekko:shape` and
`/spekko:build`? See
[Coming from an earlier version](docs/getting-started.md#coming-from-an-earlier-version).

</details>

## Safe by default

- **Guard hook.** In projects that use Spekko, a hook checks every shell and
  file tool call, also when the session was opened in another folder. It blocks
  commits and pushes on the main branch, force-pushes, destructive commands, and
  access to the protected paths (`.env`, keys, raw data). It reads the command as
  text: it stops accidents and is not a sandbox. Some organizations only allow
  their own hooks, and there the guard does not run: `/spekko:init` and
  `/spekko:status` tell you.
- **Merging.** In `code` mode the guard blocks the agent from merging into the
  main branch. In `result` mode it allows one exact command, which merges one
  branch. Waiting for your acceptance is a rule the agent follows; the guard
  cannot check it.
- **Rules with tests.** `spekko-lint` finds broken references between rules and
  tests, and active rules that nothing tests, with no AI involved.

## Contributing

Contributor rules and the repository layout are in [CLAUDE.md](CLAUDE.md).
Before a commit, run `bash tests/guard_test.sh`, `bash tests/lint_test.sh` and
`claude plugin validate .`.

To try your copy in a project, open one session with `claude --plugin-dir <your
copy>`, or install it with `claude plugin marketplace add <your copy>` and
`claude plugin install spekko@spekko`. `/spekko:init` then leaves the plugin out
of the project's settings, so that the published version is not turned on, and
marks the project's `spekko_version` with `+unreleased`.

## License

[MIT](LICENSE)
