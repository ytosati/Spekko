---
name: init
description: Set up Spekko in the current project, new or existing. Looks at the repository, asks one short round of questions, and writes spekko/ (config, constitution, product, standards), the CLAUDE.md block and the permissions. With "upgrade", brings a project up to the installed version. Use when the maintainer asks to start using Spekko in a project.
disable-model-invocation: true
argument-hint: "[what you want to build, for a new project] [or: upgrade]"
---

Set up Spekko in this project. Arguments: $ARGUMENTS

Templates are in `${CLAUDE_PLUGIN_ROOT}/templates/`. Read
`${CLAUDE_PLUGIN_ROOT}/reference/operating-rules.md`,
`${CLAUDE_PLUGIN_ROOT}/reference/modes.md` and
`${CLAUDE_PLUGIN_ROOT}/reference/git.md` first. When `spekko/config.yaml`
exists, go to "Upgrade" if asked, otherwise offer `/spekko:status` or
"Upgrade" and stop: never overwrite spekko files.

## 1. Look

1. The project must be a Git repository with a clean tree. Without a
   repository, offer `git init -b main`. Files already there become the first
   commit, on the main branch: write `.gitignore` first, leave out secrets, data
   and generated files, show the list, and add them by name. When
   `git config user.name` or `user.email` is missing, ask for it and set it for
   this repository only.
2. **Existing** when there are source files beyond documentation and
   configuration; otherwise **new**.
3. Detect the languages and frameworks, the test, type-check, lint and run
   commands, the main branch (`git symbolic-ref --short HEAD`), the areas, the
   existing agent instructions and contributing guides, the secret files and
   data folders to protect, and whether there is a remote.
4. Detect the packs, by the "init" step of each file in
   `${CLAUDE_PLUGIN_ROOT}/reference/packs/`.
5. Detect the critical areas, in the code or in the goal: accounts and access,
   secrets, money, personal data, contracts others depend on.
6. Detect **a method already in place**: workflow rules in `CLAUDE.md`, a spec
   or task list for the whole product, and skills, agents or hooks that plan,
   build, review or commit. Two methods at once contradict each other, so one
   must lead: see "A method already in place".
7. Detect what would stop the work: dependencies that are not installed, `ask`
   permissions that cover what Spekko runs (step 4), and whether the guard and
   the permissions of the project have any effect (operating rules, "The
   guard").

## 2. Ask once

One round, at most three questions, in cards (operating rules, "How to ask"),
each answerable without looking anything up. Leave out what the arguments or the
detection settled; past three, the critical areas become a default to report:

- **New project:** what it is, who it is for, and anything it must not do.
- **Mode:** `result` or `code`, by the first two rows of the modes table and
  "Choosing".
- **Method already in place**, when there is one: Spekko takes over the workflow
  (recommended; say in one line each what it replaces and what it keeps), or
  stop here and leave the project as it is.
- **What Spekko may do**, when step 1 found something, in one card where more than
  one option can be chosen: install the dependencies, naming the commands; run
  without asking the commands the project asks about, naming them.
- **Critical areas** (`code` mode only): the ones detected, saying that they
  get written rules, tests first, and the closest review. In `result`, decide
  them.

Everything else is a default to report in step 5, not a question. The
conversation language is the maintainer's; the artifact language is that of the
existing code and documents, or the maintainer's in a new project.

## 3. Write

In a repository with no commits, first make an empty one on the main branch
(`git commit --allow-empty -m "chore: <start the repository>"`), so there is a
branch to merge into, and push it when there is a remote. Then create
`chore/setup-spekko`.

Fill the templates and leave no `{{placeholder}}`:

| Template | Destination |
|---|---|
| `config.yaml` | `spekko/config.yaml`, with `spekko_version` as "Version" says; its `mode` stays `code`, so that merging is never inherited |
| `config.local.yaml` | `spekko/config.local.yaml`, with the mode and the conversation language |
| `constitution.md` | `spekko/constitution.md`: the stack and the rules detected or answered |
| `product.md` | `spekko/product.md` |
| `standards/code.md` | `spekko/standards/code.md`, adapted to the stack and to the conventions already there |
| `claude-md-section.md` | a block in `CLAUDE.md`, between its markers |

- **Deliveries** in `product.md`. New project: three to six, in order, the
  first being the thinnest version that runs end to end. Existing project: the
  first change the maintainer wants, when they named one.
- **New project without a stack:** choose the simplest common one that fits the
  goal. In `code` mode, say the alternative.
- **Version:** the one in `${CLAUDE_PLUGIN_ROOT}/.claude-plugin/plugin.json`,
  followed by `+unreleased` when `[Unreleased]` in
  `${CLAUDE_PLUGIN_ROOT}/CHANGELOG.md` has entries.
- **Lint:** `tr -d '\r' < ${CLAUDE_PLUGIN_ROOT}/bin/spekko-lint.sh >
  spekko/bin/spekko-lint.sh`, since bash fails on CRLF.
- **`.gitignore`:** `spekko/config.local.yaml`, `CLAUDE.local.md` and
  `.claude/settings.local.json`, plus the secret files and data folders
  detected. **`.gitattributes`:** `*.sh text eol=lf`.

`decisions.md`, `specs/` and `context.md` are created when the first one is
needed.

## 4. Connect Claude Code

- Merge `settings.json` into `.claude/settings.json`: keep what is there and
  never remove a deny. Add allow entries for `git add`, `git commit`,
  `git push`, `git switch`, `git pull --ff-only`, `gh pr create`,
  `gh pr checks`; add deny `Read` and `Edit` entries for each protected path.
- **An `ask` wins over an `allow`.** List every `ask` entry of
  `.claude/settings.json` and `.claude/settings.local.json` that covers a command
  allowed here: not only `git add`, `commit`, `push` and `switch`, but also a
  broad one such as `git branch *`, `git merge *` or `gh pr create *`. Each would
  stop a step. With the maintainer's yes, take them out of `ask`, and add nothing
  broader than the entries above. The others stay, such as `git checkout *`, which
  Spekko does not use and which can discard work. One in `~/.claude/settings.json`
  is only mentioned. A deny never changes. Where the permissions of the project
  have no effect, say so and do not ask.
- When you may not change this file, or remove another one, follow "What you may
  not do yourself" in the operating rules.
- **Where Spekko comes from.** See the source of its marketplace with
  `claude plugin marketplace list`, or in `plugins/known_marketplaces.json` of
  the Claude folder (`~/.claude`). It is a local copy when that source is a
  folder or a file, or when `${CLAUDE_PLUGIN_ROOT}` is outside the Claude
  folder. Then leave out `enabledPlugins` and `extraKnownMarketplaces`, which
  would turn on the published version, and say so in the report; when the file
  already has them, say which version they turn on and ask. Otherwise, use the
  name of that marketplace in both keys.
- In `result` mode, allow `Bash(git merge --no-ff --no-edit *)` and
  `Bash(gh pr merge --merge *)` in `.claude/settings.local.json`, so that
  accepting a demo saves it without another question.
- When the guard is not active, say it in the report, with the reason.
- When merging into the main branch deploys (a workflow, or the hosting), say it
  in the constitution: saving then asks first.
- In `code` mode, when two or more areas have different stacks, offer one agent
  per area from `agent-area.md`.

## 5. Finish

1. **Existing project:** follow the steps of `${CLAUDE_PLUGIN_ROOT}/skills/map/SKILL.md`
   for the whole system, on this branch, without its "Finish".
2. **With the commands settled,** add allow entries for the gate commands and
   `commands.run`, ending in `*` so that they also cover a part of the tests, and,
   with the `delivery` pack, write the CI workflow as the pack says.
3. Commit (`chore(spekko): <set up Spekko>`) and save as the mode says. Work
   may start before the setup is merged.
4. Report in at most ten lines, as the mode says: what was found, what already
   fails and the fix proposed, how the tests were divided, the defaults chosen
   and that they can be changed by asking, and the first delivery. End with the
   fresh start (modes): `/clear`, then `/spekko:do` begins it.

## A method already in place

When the maintainer agrees that Spekko takes over the workflow, the method
changes and the product does not.

**Understand first.** Read the workflow rules, the goal and the headings of the
spec, the state of the plan and the task list, the decisions, and the recent
history. Before writing anything, show in at most fifteen lines what was
understood, and correct it with the maintainer:

- what the finished product is meant to be, and for whom;
- what already works, and what is still missing to get there;
- the rules that never bend;
- anything the current method does that Spekko has no place for.

`product.md` and the constitution are written from this. Then:

- **Product rules** (stack, non-negotiable rules, languages) move from
  `CLAUDE.md` to the constitution, word for word. What describes the product or
  its commands stays in `CLAUDE.md`.
- **Workflow rules** (when to plan, commit, review, merge) leave `CLAUDE.md`;
  the Spekko block takes their place. Show both lists before changing them.
- **An existing spec** stays where it is, with its IDs. Add to the
  constitution: "`<path>` describes the behavior; a delivery that changes it
  updates it on the same branch". Read it by ID or heading, never whole. A rule
  of a critical area goes to `spekko/specs/` when a delivery first changes it,
  citing the old ID. When its rules have IDs, name it under `existing_spec` in
  the config, with the document of manual checks if there is one: `spekko-lint`
  then lists the rules that nothing tests, those not built yet included.
- **Existing code standards** win: `spekko/standards/code.md` is one line that
  points to them. Rules about branches, commits and merging are workflow; those
  about versions, releases and compatibility move to the constitution.
- **An existing decision log** stays and keeps being used:
  `spekko/decisions.md` is one line that points to it.
- **Open tasks** become deliveries, one line for each result a person can see,
  not one for each task. Link the old list for the detail.
- **Skills, agents and hooks** with the same purpose as Spekko's: list them, and
  remove them on the setup branch only with the maintainer's yes; Git keeps
  them. The settings that name a hook change before its file goes. Agents that
  know the stack of an area are kept, reworded to the brief and report of
  `agent-area.md`, and named in `areas:`. Other hooks stay; when one blocks what
  Spekko needs, say which.
- **Check nothing was lost:** every rule that never bends is in the
  constitution, and every open milestone leads to a delivery. List what has no
  place, and ask.

## Upgrade

1. The tree is clean and no Spekko branch is unfinished; otherwise finish it
   first. Work on `chore/upgrade-spekko`.
2. Copy the lint again, refresh the `CLAUDE.md` block, and add the config keys
   that are missing, and those of "Where Spekko comes from" when they now apply.
   List the entries of `${CLAUDE_PLUGIN_ROOT}/CHANGELOG.md` after the project's
   version that affect it, and set `spekko_version`. A version with
   `+unreleased` already had part of the release that followed: check each entry
   of that release in the project, and list only what is missing.
3. With `spekko: 1`, also bring the project to the single flow, without
   deleting anything:
   - `spekko: 2`; `mode: code` in the shared config and, in the local one,
     `result` when `experience.version` was `simplified`, otherwise `code`, with
     the permissions of step 4 for `result`;
   - `limits.slice_max_changed_lines` becomes `limits.max_changed_lines`, and
     `prove.extra_checks` becomes `demo.extra_checks`;
   - remove `profile`, `project.preset`, `control`, `experience`, `tutorial`,
     `prove`, `git.autonomy`, `git.slice_branch` and `limits.slice_max_tasks`.
     A kind in `control.ask_on` that "When to stop" of the operating rules does
     not cover becomes a constitution rule;
   - the open items of `roadmap.md` become the deliveries of `product.md`;
   - remove `Bash(git merge *)` and `Bash(gh pr merge *)` from `ask` in
     `.claude/settings.json`: the guard hook covers them.
4. Specs and closed slices stay as they are. Say which files are no longer read
   (`spekko/roadmap.md`, `spekko/slices/`, `spekko/standards/git.md`), so that
   the maintainer decides whether to keep them.
5. Commit and save as the mode says.
