---
name: init
description: Set up Spekko in the current project, greenfield or brownfield. Interviews the maintainer briefly, then writes spekko/ (config, constitution, product, roadmap, standards), the CLAUDE.md section, the project permissions and, optionally, one agent per code area. Use when the maintainer asks to start using Spekko in a project.
disable-model-invocation: true
argument-hint: "[optional: greenfield | brownfield] [optional: study | product | commercial] [or: upgrade]"
---

Set up Spekko in this project. Templates are in `${CLAUDE_PLUGIN_ROOT}/templates/`;
the method is in `${CLAUDE_PLUGIN_ROOT}/docs/methodology.md` and the rules in
`${CLAUDE_PLUGIN_ROOT}/reference/`. Arguments: $ARGUMENTS

## 1. Look before asking

1. If `spekko/config.yaml` exists, stop: offer `/spekko:status`, or a re-run of
   a single step (permissions, agents, CI) on request. Never overwrite spekko
   files. With `upgrade` as argument, refresh only `spekko/bin/spekko-lint.sh`
   from the plugin, add config keys the project lacks (as comments with their
   defaults, never changing existing values), list what changed, and commit on
   `chore/upgrade-spekko`.
2. `git status`: a repository is required and the working tree must be clean.
   If there is no repository, offer `git init`.
3. Detect the kind: **brownfield** when the repository has source files beyond
   documentation and configuration, otherwise **greenfield**. An argument wins.
4. Detect what you can without asking: languages and frameworks (manifest
   files), test, type-check, lint and run commands (scripts in manifests,
   Makefile, CI workflows), the main branch, top-level folders that look like
   areas, existing `CLAUDE.md`, `.claude/settings.json`, secret files (`.env*`,
   key files) and data folders to protect. Read existing agent instructions
   and contributing guides: conventions already written there are kept.
5. Detect the packs that apply, from `${CLAUDE_PLUGIN_ROOT}/reference/packs/`
   (each pack's "init" step says what to look for). For example, the `ai` pack
   when the manifests name torch, tensorflow, scikit-learn, transformers, an
   LLM provider SDK, LangChain, LlamaIndex or a vector store, or when the
   repository has notebooks or evaluation folders.

## 2. Interview (one round of up to four questions, a second only if needed)

Ask only what detection could not settle, with proposed answers to confirm;
combine related items into one question:
- the preset (`study`, `product`, `commercial`), proposed from detection by
  the rules in `${CLAUDE_PLUGIN_ROOT}/reference/presets.md`; it sets the
  defaults of the next three items, so ask about those only when the
  maintainer wants to change them;
- conversation language and artifact language;
- profile (lite, standard, strict) with one line on each;
- control level (guided, recommended, auto) and git autonomy (push, commit,
  ask), from `${CLAUDE_PLUGIN_ROOT}/reference/control.md` and
  `${CLAUDE_PLUGIN_ROOT}/reference/git.md`, as one question with combined
  options;
- critical areas (secrets, accounts, payments, personal data, ownership...);
- the packs detected, to confirm, each with the options its "init" step
  proposes (for `ai`: the evaluation command and whether it is paid,
  `demo.kind: model`, protected raw data);
- for greenfield: the goal in two sentences, the users, and what is out of scope.

## 3. Write the files

Fill the templates; leave nothing as a `{{placeholder}}`. Where a value is
unknown, write a short `[DECIDE]` line instead.

| Template | Destination |
|---|---|
| `config.yaml` | `spekko/config.yaml` |
| `config.local.yaml` | `spekko/config.local.yaml` (conversation language set) |
| `constitution.md` | `spekko/constitution.md` (stack and rules detected or answered; existing project rules moved here, not duplicated) |
| `product.md` | `spekko/product.md` (greenfield: from the interview; brownfield: goal and a first capability list, status `planned` or `as-is`) |
| `roadmap.md` | `spekko/roadmap.md` |
| `decisions.md` | `spekko/decisions.md` (not for the `study` preset; created at the first decision) |
| `standards/code.md`, `standards/git.md` | `spekko/standards/` (adapted to the stack and to conventions already in the project) |

Also create the empty folders `spekko/specs/` and `spekko/slices/` (with a
`.gitkeep`), and copy `${CLAUDE_PLUGIN_ROOT}/bin/spekko-lint.sh` to
`spekko/bin/spekko-lint.sh` unchanged (its `spekko-lint-version` line tells
`upgrade` which version the project has). The project keeps its own copy so
CI needs neither the plugin nor the network.

Roadmap seed:
- greenfield: Next = `S1 Walking skeleton`: the thinnest end-to-end path
  through the real stack, with the gate commands and CI running;
- brownfield: Next = `/spekko:map` and then the first change the maintainer
  wants.

## 4. Wire Claude Code

1. **CLAUDE.md**: add the block from `claude-md-section.md` (between the
   `spekko:start` and `spekko:end` markers), or replace an existing block. Move
   rules already in CLAUDE.md that belong in the constitution only with the
   maintainer's agreement.
2. **Permissions**: merge `settings.json` into `.claude/settings.json` (keep
   existing entries; never remove a deny). Then add, by `git.autonomy`:
   - `push`: allow `Bash(git add *)`, `Bash(git commit *)`,
     `Bash(git push *)`, `Bash(git switch *)`, `Bash(git checkout -b *)`,
     `Bash(git pull --ff-only*)`;
   - `commit`: the same, with `Bash(git push *)` under ask;
   - `ask`: `git add`, `git commit` and `git push` under ask.
   Add allow entries for the gate commands (for example `Bash(npm run test*)`)
   and deny `Read` and `Edit` entries for each protected path. When
   `git.ai_attribution` is true, remove the `attribution` key.
3. **.gitignore**: add `spekko/config.local.yaml` and `CLAUDE.local.md`.
4. **Agents per area** (not for the `study` preset; offer, default yes when there are two or more areas
   with different stacks): for each area, write `.claude/agents/<area>-dev.md`
   from `agent-area.md`, with the stack conventions detected, and set the
   area's `agent:` in the config.
5. **CI** (by preset: none for `study`, offered for `product`, written for
   `commercial`): fill `${CLAUDE_PLUGIN_ROOT}/templates/ci/github-actions.yml`
   with the setup steps and the fast and slow gate commands, or write the
   equivalent for the hosting the remote uses.

The guard hook ships with the plugin; it acts only in projects that have
`spekko/config.yaml`. Tell the maintainer to enable the plugin for the project
(`claude plugin install spekko@spekko --scope project`) so collaborators get it.

## 5. Finish

1. Show the files created and changed, the open `[DECIDE]` lines, and the next
   step: `/spekko:shape` (greenfield) or `/spekko:map` (brownfield).
2. Commit the setup on a branch `chore/setup-spekko` following
   `${CLAUDE_PLUGIN_ROOT}/reference/git.md` (`chore(spekko): set up the
   spec-driven workflow`), push it per autonomy, and propose the pull request.

Report in the conversation language.
