---
name: commit
description: Commit the current changes by hand, following the project's git standards - scope check, secret check, spec check, Conventional Commits message with the Refs footer. Use when the maintainer asks to commit outside /spekko:build, /spekko:adjust or /spekko:quick.
disable-model-invocation: true
argument-hint: "[optional: task or slice id]"
---

Commit the current changes for $ARGUMENTS, following
`${CLAUDE_PLUGIN_ROOT}/reference/git.md` and `spekko/standards/git.md`.

1. `git status` and `git diff` (staged and unstaged). Never on the main
   branch.
2. Scope: one logical change? If not, propose a split into several commits.
3. Secrets: nothing that looks like a key, and nothing under protected paths.
4. Spec: a change of behavior has its spec change on this branch. A
   user-visible change has its documentation updated, or flag it.
5. Message in the artifact language, with `Refs:` (the task, the slice, or
   none for work outside slices). Stage the listed files by name and commit;
   with autonomy `ask`, show the message and the files first and wait.
6. Push per autonomy (nothing to push without a remote). Show
   `git log -1 --stat`.

When `tutorial: true` is set in `spekko/config.local.yaml` or
`spekko/config.yaml`, also follow `${CLAUDE_PLUGIN_ROOT}/reference/tutorial.md`.
With `experience.version: simplified`, follow
`${CLAUDE_PLUGIN_ROOT}/reference/experience.md`.
