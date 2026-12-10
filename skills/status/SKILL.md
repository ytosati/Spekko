---
name: status
description: Show where the project stands in the Spekko loop - current slice and its step, tasks done and pending, open DECIDE and ASSUMED items, branch and gate state, and the next action. Read-only. Use when the maintainer asks what is going on, where things stand, or what to do next.
allowed-tools: Read, Grep, Glob, Bash(git status*), Bash(git log*), Bash(git branch*), Bash(git rev-parse*)
---

Report the state of the project. Read-only: change nothing.

1. Read `spekko/config.yaml` and `spekko/config.local.yaml` (profile, control
   level and `ask_on`, git autonomy) and `spekko/roadmap.md`. If Spekko is not
   set up, say so and suggest `/spekko:init`.
2. Current slice ("Now"): its file, status, tasks ticked and pending by lane,
   open `[DECIDE]`, `[ASSUMED]` awaiting G2, review findings, and the last
   evaluation results against their thresholds (ai pack).
   Active milestone (when the roadmap has them): its exit criterion, its
   progress (route items closed out of all), and the route itself, one line
   per item marked done, current or open.
3. Git: current branch, whether it matches the slice branch, uncommitted
   changes, commits not pushed, whether it is behind the main branch. Without
   a remote, say the project is local and skip what needs one.
4. Slices `closed` but not merged (built, not done), with their pull requests
   or, without a remote, the commands that merge them.
5. Next one or two roadmap items (the first open route items), with the
   command that shapes the first.
6. The next action, as one command: `/spekko:shape`, `/spekko:build`,
   `/spekko:adjust`, `/spekko:close`, or the maintainer's gate (G1 or G2).

Reply in the conversation language, in at most fifteen lines.

When `tutorial: true` is set in `spekko/config.local.yaml` or
`spekko/config.yaml`, also follow `${CLAUDE_PLUGIN_ROOT}/reference/tutorial.md`.
With `experience.version: simplified`, follow
`${CLAUDE_PLUGIN_ROOT}/reference/experience.md`.
