---
name: status
description: Show where a Spekko project stands - the work in progress, what waits for the maintainer, what was delivered and what comes next. Read-only. Use when the maintainer asks what is going on, where things stand, or what to do next.
allowed-tools: Read, Grep, Glob, Bash(git status*), Bash(git log*), Bash(git branch*), Bash(git rev-parse*), Bash(git remote*), Bash(gh pr list*), Bash(gh pr checks*)
---

Report the state of the project. Read-only. The state comes from Git and from
`spekko/product.md`; no other file holds it.

1. Read `spekko/config.yaml`, `spekko/config.local.yaml` and
   `spekko/product.md`. Without them, suggest `/spekko:init` and stop.
2. **In progress:** the unfinished branches, as the Git reference
   (`${CLAUDE_PLUGIN_ROOT}/reference/git.md`) defines them. For the current one,
   its plan, what its commits did since, changes not committed, and where it
   stands: accepted when its delivery is ticked, waiting for an answer on the
   demo when no code changed since the last review commit, being built
   otherwise.
3. **Waiting for the maintainer:** a demo to answer, pull requests to
   merge (without a remote, the commands that merge), checks that failed. When
   the guard is not active
   (`${CLAUDE_PLUGIN_ROOT}/reference/operating-rules.md`, "The guard"), say it in
   one line.
4. **Delivered and next:** ticked deliveries out of all, the last one, and the
   next one.
5. **One next action**, in one line.

At most twelve lines, in the conversation language, worded as
`${CLAUDE_PLUGIN_ROOT}/reference/modes.md` says. In `result` mode: what works
today, what is being made, what is needed from the person, and nothing about
Git.
