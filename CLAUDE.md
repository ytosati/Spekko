# Spekko

A Claude Code plugin: a spec-driven development framework that works in short
vertical slices, for greenfield and brownfield projects. See `README.md` and
`docs/methodology.md`.

## Layout

- `skills/<name>/SKILL.md`: the `/spekko:<name>` skills.
- `agents/<name>.md`: the agents (`spekko:<name>`).
- `hooks/`: the guard hook (`hooks.json`, `guard.sh`).
- `reference/`: rules the skills follow. A rule lives in one file there; skills
  point to it with `${CLAUDE_PLUGIN_ROOT}/reference/...` instead of repeating it.
- `templates/`: files `/spekko:init` writes into a project.
- `docs/`: the method and the guides for people; `docs/pt-BR/` is the
  Portuguese guide and is kept in step with the English documents.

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
  `hooks/guard.sh` adds or updates a case.
- CI (`.github/workflows/checks.yml`) runs the guard tests on Linux, macOS and
  Windows and parses every JSON file.

## Git

Conventional Commits (`type(scope): description`, imperative, up to 72
characters), scopes such as `skills`, `agents`, `hooks`, `templates`, `docs`.
Stage files by name. The version in `.claude-plugin/plugin.json` follows
Semantic Versioning and changes in the commit that prepares a release, with an
entry in `CHANGELOG.md`.
