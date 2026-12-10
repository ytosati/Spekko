# Operating rules

Rules every Spekko skill and agent follows. Skills point here instead of
repeating them.

## Read first

1. `spekko/config.yaml`, then `spekko/config.local.yaml` when it exists (its
   values win).
2. `spekko/constitution.md`.
3. Only the parts of the specs a task cites: search by ID or heading; never read
   every spec whole.
4. For each pack under `packs:`, `${CLAUDE_PLUGIN_ROOT}/reference/packs/<pack>.md`,
   and apply its "Steps by skill" entry for the current skill. Pass the
   relevant pack checks to subagents in their briefs.
5. When `tutorial: true` is set, [`tutorial.md`](tutorial.md): explain the
   step as it says. Subagents never get tutorial instructions.
6. When `experience.version: simplified` is set,
   [`experience.md`](experience.md): ask and say only what it says, keeping
   the parts listed under `experience.keep`. Subagents work as usual.
6. When `experience.version: simplified` is set,
   [`experience.md`](experience.md): ask and say only what it says, keeping
   the parts listed under `experience.keep`. Subagents work as usual.

If `spekko/config.yaml` does not exist, stop and suggest `/spekko:init`.

## Language

- Reply and report in `language.conversation`.
- Write everything that goes into the repository (code, comments, specs, slice
  files, commit messages, pull requests) in `language.artifacts`, except the
  fixed markers of [`formats.md`](formats.md#fixed-markers), which stay in
  English.

## When to stop and when to continue

Resolve the control level first ([`control.md`](control.md)): a `--guided`,
`--recommended`, `--auto` or `--pilot` flag in the arguments, then
`control.level` in the local config, then in the shared config. Remove the
flag from the arguments before reading them.

Always stop and ask (hard stops), whatever the level, when:

- a constitution rule would be broken, or a critical area's rule is unclear;
- a `[DECIDE]` item blocks the work (at `pilot`, a business one; formats:
  markers);
- an action is irreversible or outside the slice branch (merge into the main
  branch, except the pilot's local merge of the git reference; deleting
  branches or data; publishing);
- the gate still fails after `limits.fix_rounds` attempts.

Also ask for every kind of decision listed in `control.ask_on`.

Any other decision follows the control level: at `guided` it is asked, with
the recommendation first; at `recommended` and `auto` the agent takes the
simplest reading that satisfies the spec, writes it under "Decisions taken" in
the slice file with the `[ASSUMED]` marker and its kind, and continues. At
`pilot`, only technical decisions are taken this way; a business one is a
question (control: "Pilot"). Every assumption is shown at gate G2, in the
pull request or in the local hand-off.

Questions are batched: one round of up to four, each with options and the
recommended one first.

## The automatic gates

- **Fast gate**, before every commit: the commands in `commands.test`,
  `commands.typecheck`, `commands.lint` and `commands.migrations` that apply
  to the changed areas (all of them before the last commit of a slice).
- **Slow gate**, at Prove and at Close only: `commands.e2e`, `commands.eval`,
  `commands.audit`, `commands.build` and `commands.smoke`, when set. They are
  slow or cost money, so they never run per commit.

Never weaken, skip or delete a test, lower a threshold or change an evaluation
set to make a gate pass; when a test looks wrong, record it as a review
finding.

The structural check is `bash spekko/bin/spekko-lint.sh`, or
`bash ${CLAUDE_PLUGIN_ROOT}/bin/spekko-lint.sh .` when the project has no copy
yet (offer `/spekko:init upgrade` to add it).

## Done is the maintainer's

The agent finishes a slice as `closed`: gates passed, pull request open. A
slice is `done` only when it is merged into the main branch, which the agent
never does; the next `/spekko:shape` records it.

## Scope

- Build only what the slice's demo needs. No fields, endpoints, options or code
  paths for a later slice.
- Behavior that is not delivered yet is absent, never faked or shown disabled.
- A finding about a closed slice becomes an item in the roadmap, not an edit of
  the closed slice file.
- New dependencies are listed in the shape. They are asked about when
  `new-dependency` is in `control.ask_on` (the default) or the constitution
  requires approval.

## Areas and parallel work

- `areas` in the config map paths to the agent that changes them. An agent
  changes files only in its area; shared files (lockfiles, root configuration)
  are changed by the orchestrating session, not by a lane.
- Lanes run in parallel only when their paths do not overlap. Lane agents never
  commit; the orchestrating session runs the gate and commits.

## Briefs for subagents

A brief names the slice file, the task IDs, the spec IDs to read, the files to
start from, and asks for a report of at most ten lines: files changed,
decisions taken, test results, open doubts. Agents do not read whole specs.

## Writing in the repository

- Describe the project only: no first person, no personal context, no
  references to conversations or to how the work was organized.
- No AI attribution in commits or pull requests unless `git.ai_attribution` is
  true.
- Never write a secret, a value from a protected path or real personal data
  into the repository, a log or a report.
