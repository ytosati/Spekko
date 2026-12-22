# Spekko

A Claude Code plugin: a method for building software with AI, sized by the risk
of each change, for greenfield and brownfield projects. See `README.md` and
`docs/methodology.md`.

## Layout

- `skills/<name>/SKILL.md`: the `/spekko:<name>` skills (`init`, `map`, `do`,
  `status`).
- `agents/<name>.md`: the agents (`spekko:<name>`).
- `hooks/`: the guard hook (`hooks.json`, `guard.sh`).
- `bin/spekko-lint.sh`: the structural check; `/spekko:init` copies it into
  each project.
- `reference/packs/`: optional modules.
- `reference/`: rules the skills follow. A rule lives in one file there; skills
  point to it with `${CLAUDE_PLUGIN_ROOT}/reference/...` instead of repeating it.
- `templates/`: files `/spekko:init` writes into a project.
- `docs/`: the method and the guides for people; `docs/pt-BR/` is the
  Portuguese guide and is kept in step with the English documents
  (`docs/examples.md` with `docs/pt-BR/exemplos.md`).
- `assets/`: the logo.

## Writing rules

- Everything in this repository is in English, except `docs/pt-BR/`.
- Content describes the framework only: no first person, no personal context,
  no references to conversations or to a specific project.
- Skills and agents are instructions for a model: imperative, short, one rule
  per line, no repetition of what `reference/` already says.
- Every skill and agent has `name` and `description` in its frontmatter; the
  description says what it does and when to use it.
- A change of behavior updates, in the same commit, the skill or agent, the
  reference file, the templates it affects, the English docs and the
  Portuguese guide.

## Checks

- `bash tests/guard_test.sh`: the guard hook's cases. Any change to
  `hooks/guard.sh` adds or updates a case. The guard runs before every tool
  call: keep the common path free of extra processes (bash regular
  expressions, not grep or sed).
- `bash tests/lint_test.sh`: the lint script's cases. Any change to
  `bin/spekko-lint.sh` adds or updates a case and bumps its
  `spekko-lint-version` line.
- `claude plugin validate .` before every commit.
- CI (`.github/workflows/checks.yml`) runs both suites on Linux, macOS and
  Windows, parses every JSON file, and checks that every skill the README
  names is committed.
- Scripts use only bash, git, awk and POSIX tools that behave the same on
  GNU, BSD (macOS) and Git Bash.

## Git

Conventional Commits (`type(scope): description`, imperative, up to 72
characters), scopes such as `skills`, `agents`, `hooks`, `templates`, `docs`.
Stage files by name. The version in `.claude-plugin/plugin.json` follows
Semantic Versioning and changes in the commit that prepares a release, with an
entry in `CHANGELOG.md`. Until then, changes are listed under `[Unreleased]`:
`/spekko:init` reads it to mark a project set up from an unreleased copy.
`plugin.json` never carries a development version, because a new version on
`main` reaches every project.
