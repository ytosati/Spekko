---
name: init
description: Set up Spekko in the current project, greenfield or brownfield. Interviews the maintainer briefly, then writes spekko/ (config, constitution, product, roadmap, standards), the CLAUDE.md section, the project permissions and, optionally, one agent per code area. Use when the maintainer asks to start using Spekko in a project.
disable-model-invocation: true
argument-hint: "[optional: greenfield | brownfield] [optional: personal | product | commercial] [or: upgrade]"
---

Set up Spekko in this project. Templates are in `${CLAUDE_PLUGIN_ROOT}/templates/`;
the method is in `${CLAUDE_PLUGIN_ROOT}/docs/methodology.md` and the rules in
`${CLAUDE_PLUGIN_ROOT}/reference/`. Arguments: $ARGUMENTS

## 1. Look before asking

1. If `spekko/config.yaml` exists, stop: offer `/spekko:status`, or a re-run of
   a single step (the CLAUDE.md block, permissions, agents, CI) on request. Never overwrite spekko
   files. With `upgrade` as argument: read `spekko_version` from the config
   (missing: a project set up before it was recorded), refresh only
   `spekko/bin/spekko-lint.sh` from the plugin, add config keys the project
   lacks (as comments with their defaults, never changing existing values),
   add the allow entries of step 4.2 that `.claude/settings.json` lacks
   (never removing a deny),
   set `spekko_version` to the plugin's version (`version` in
   `${CLAUDE_PLUGIN_ROOT}/.claude-plugin/plugin.json`), list what changed,
   with the entries of `${CLAUDE_PLUGIN_ROOT}/CHANGELOG.md` after the
   project's version that affect a project, and commit on
   `chore/upgrade-spekko`.
2. `git status`: a repository is required and the working tree must be clean.
   If there is no repository, offer `git init`. Commits need a name and an
   email (`git config user.name`, `git config user.email`): when either is
   missing, ask for them and set them for this repository only. Note whether
   there is a remote (`git remote`); without one, Spekko works locally (the
   git reference, "Without a remote").
   A repository with no commits (new, or `git init` just run) gets an empty
   first commit on its main branch at the start of step 3, once the artifact
   language is known and before any file is written, so the main branch
   exists for the setup to merge into:
   `git commit --allow-empty -m "chore: <start the repository>"`, the
   description in `language.artifacts` (for example
   `chore: iniciar o repositório`). The main
   branch is the one HEAD names (`git symbolic-ref --short HEAD`). With a
   remote, push it (`git push -u origin <main>`) at `push` autonomy, since an
   empty commit has nothing to review; otherwise give the maintainer the
   command.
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

The maintainer may be new to Spekko: every choice must be clear without
looking anything up.

1. Open with an orientation of at most five lines, in the conversation
   language: what the setup writes, that it asks one short round of
   questions, that each question has a recommended answer based on what was
   detected, and that every answer can be changed later in
   `spekko/config.yaml`.
2. Ask only what detection could not settle; combine related items into one
   question. Use the structured question tool when available.
3. Explain before asking. Each option says, in one line, what changes in
   daily work and when to choose it, worded from the "Choosing" tables of
   the references, not from memory. The recommended option comes first, with
   the reason from detection (for example "recommended: product, because the
   repository has tests and CI but no deploy files").

The questions:
- **Version.** First, since it shapes the rest. Show the "Choosing a
  version" table of `${CLAUDE_PLUGIN_ROOT}/reference/experience.md`, and in
  the same round, as a multi-select, the parts a simplified version can keep
  (`git`, `code`, `advanced`), one line each from its "Keeping parts in full"
  table. Recommend `complete` when the repository already has code or the
  maintainer writes in technical terms, otherwise `simplified`. Saved under
  `experience` in `spekko/config.local.yaml`. With `simplified` and without
  `advanced`, follow that file's setup rules: of the questions below, only
  the tutorial, the pilot (with `personal`) and the greenfield goal are
  asked.
- **Tutorial.** One line on what it is: Spekko explains each step as the
  maintainer works (where they are in the loop, what happened, what to look
  at, the next command), following
  `${CLAUDE_PLUGIN_ROOT}/reference/tutorial.md`. On is recommended unless
  the maintainer knows Spekko. Saved in `spekko/config.local.yaml`.
- **Preset.** Show the "Choosing a preset" table of
  `${CLAUDE_PLUGIN_ROOT}/reference/presets.md` first, then ask, proposing a
  preset by the rules in that file. A fourth option, "custom", asks the
  profile, the control level and the Git autonomy one by one in the second
  round, each with the "Choosing" table of `profiles.md`, `control.md` and
  `git.md`.
- **Pilot**, with the `personal` preset: offer it in one line, from the
  `pilot` row of the "Choosing a level" table of `control.md` (the agent goes
  on slice after slice and stops only for business decisions). Chosen:
  `control.level: pilot`, and `git.merge: agent-local` when there is no
  remote. Not chosen: `recommended`.
- **Critical areas.** Say in one line what marking an area does (tests
  written before the code, its own review, a security sweep at close), then
  propose the areas detected (secrets, accounts, payments, personal data,
  ownership...).
- **Packs detected.** One line per pack on what it adds (the first paragraph
  of its file), each with the options its "init" step proposes (for `ai`:
  the evaluation command and whether it is paid, `demo.kind: model`,
  protected raw data).
- **Languages**, only when the maintainer's messages and the existing code
  do not settle them: the conversation language (replies and reports) and
  the artifact language (everything written into the repository).
- **Greenfield:** the goal in two sentences, the users, what is out of
  scope, and the stack when none was detected.

## 3. Write the files

Fill the templates; leave nothing as a `{{placeholder}}`. Where a value is
unknown, write a short `[DECIDE]` line instead. Write the content in
`language.artifacts` and keep the fixed markers in English, exactly as the
templates write them (formats: fixed markers): `## Milestones`, not
`## Marcos`. First, in a repository with
no commits, make the empty first commit of step 1.2.

| Template | Destination |
|---|---|
| `config.yaml` | `spekko/config.yaml` (`spekko_version` from the plugin's `.claude-plugin/plugin.json`; `areas` in the shape of the template's commented example) |
| `config.local.yaml` | `spekko/config.local.yaml` (conversation language, `experience` and `tutorial` set; when the stack uses a local environment such as `.venv`, the `commands` with its path for this machine, for example `.venv/Scripts/python -m pytest -q`, so they work without activating anything; `config.yaml` keeps the portable form that CI runs) |
| `constitution.md` | `spekko/constitution.md` (stack and rules detected or answered; existing project rules moved here, not duplicated) |
| `product.md` | `spekko/product.md` (greenfield: from the interview; brownfield: goal and a first capability list, status `planned` or `as-is`) |
| `roadmap.md` | `spekko/roadmap.md` |
| `decisions.md` | `spekko/decisions.md` (not for the `personal` preset; created at the first decision) |
| `standards/code.md`, `standards/git.md` | `spekko/standards/` (adapted to the stack and to conventions already in the project) |

Also create the empty folders `spekko/specs/` and `spekko/slices/` (with a
`.gitkeep`), and copy `${CLAUDE_PLUGIN_ROOT}/bin/spekko-lint.sh` to
`spekko/bin/spekko-lint.sh` unchanged but with LF line endings
(`tr -d '\r' < <plugin copy> > spekko/bin/spekko-lint.sh`): bash fails on
CRLF. The project keeps its own copy so CI needs neither the plugin nor the
network; `spekko_version` in the config tells `upgrade` which plugin version
the project came from.

Roadmap seed:
- greenfield: Milestones = `M1 <first usable version> — active`, with an exit
  criterion taken from the goal (what a person can do when it is reached),
  and its route (formats: roadmap): three to six slices drawn from the goal
  and the capabilities in `product.md`, rough and without tasks, starting
  with `S1 Walking skeleton`, the thinnest end-to-end path through the real
  stack, with the gate commands and CI running; Next = the first one or two
  route items, as `S1 Walking skeleton (M1)`;
- brownfield: Milestones = `None yet.`; Next = `/spekko:map` and then the
  first change the maintainer wants.

## 4. Wire Claude Code

1. **CLAUDE.md**: add the block from `claude-md-section.md` (between the
   `spekko:start` and `spekko:end` markers), or replace an existing block. Move
   rules already in CLAUDE.md that belong in the constitution only with the
   maintainer's agreement.
2. **Permissions and plugin**: merge `settings.json` into
   `.claude/settings.json` (keep existing entries; never remove a deny). Its
   `enabledPlugins` and `extraKnownMarketplaces` (with `autoUpdate`) turn
   Spekko on for the project and keep it updated; each collaborator still
   installs the plugin once on their machine (the README). Run no install
   command after the commit: `--scope project` rewrites this file and leaves
   the tree dirty. When Spekko was installed from another marketplace, use
   that name in both keys. Then add, by `git.autonomy`:
   - `push`: allow `Bash(git add *)`, `Bash(git commit *)`,
     `Bash(git push *)`, `Bash(git switch *)`, `Bash(git checkout -b *)`,
     `Bash(git pull --ff-only*)`;
   - `commit`: the same, with `Bash(git push *)` under ask;
   - `ask`: `git add`, `git commit` and `git push` under ask.
   Allow every command of the config, as written (`commands.test`,
   `typecheck`, `lint`, `migrations`, `e2e`, `build`, `smoke`, `run`, and the
   local copies of step 3), and the stack's environment setup, which installs
   only the project's own dependency file:
   - Python: `python -m venv .venv`,
     `.venv/Scripts/python -m pip install -r requirements.txt` and
     `.venv/bin/python -m pip install -r requirements.txt` (or the stack's
     equivalent, such as `uv sync` or `poetry install`);
   - Node: `npm ci` and `npm install` with no package name.
   Never allow installing a named package (`pip install <package>`,
   `npm install <package>`): a new dependency is the `new-dependency` question
   of `control.ask_on`. With `git.merge: agent-local`, also allow
   `Bash(git merge --no-ff --no-edit slice/*)` and take `Bash(git merge *)`
   out of ask (other merges are still asked, as every command not allowed).
   Deny `Read` and `Edit` entries for each protected path. When
   `git.ai_attribution` is true, remove the `attribution` key.
3. **.gitignore and .gitattributes**: add `spekko/config.local.yaml` and
   `CLAUDE.local.md` to `.gitignore`, and `*.sh text eol=lf` to
   `.gitattributes` (create it when missing), so scripts keep LF line endings
   on Windows checkouts (`core.autocrlf=true`).
4. **Agents per area** (not for the `personal` preset; offer, default yes when there are two or more areas
   with different stacks): for each area, write `.claude/agents/<area>-dev.md`
   from `agent-area.md`, with the stack conventions detected, and set the
   area's `agent:` in the config.
5. **CI** (by preset: none for `personal`, offered for `product`, written for
   `commercial`): fill `${CLAUDE_PLUGIN_ROOT}/templates/ci/github-actions.yml`
   with the setup steps and the fast and slow gate commands, or write the
   equivalent for the hosting the remote uses.

The guard hook ships with the plugin; it acts only in projects that have
`spekko/config.yaml`.

## 5. Finish

1. Show the files created and changed, the choices made (preset, profile,
   control level, Git autonomy, packs, critical areas, experience,
   tutorial) with one line each on what they mean, the open `[DECIDE]`
   lines, and the next step:
   `/spekko:shape` (greenfield) or `/spekko:map` (brownfield).
2. With the tutorial on, add the tour from the "init" entry of
   `${CLAUDE_PLUGIN_ROOT}/reference/tutorial.md`.
3. Commit the setup on a branch `chore/setup-spekko` following
   `${CLAUDE_PLUGIN_ROOT}/reference/git.md` (`chore(spekko): set up the
   spec-driven workflow`, the description in `language.artifacts`), push it
   per autonomy, and propose the pull request.
   Without a remote: the merge hand-off of the git reference, and the note
   that the work lives only on this computer.
4. Check that `git status` is clean after the commit, and say that the
   setup must be merged into the main branch before `/spekko:shape`: the
   slice branch starts from the main branch, and shape needs a clean tree.

Report in the conversation language.
