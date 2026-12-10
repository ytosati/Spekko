---
name: explain
description: Explain a set of changes step by step - what each part does, why it is written that way, what happens on failure, and what to check by hand. Read-only. Use when the maintainer asks to understand a diff, a slice, a task or a branch.
argument-hint: "[optional: slice id, task id, branch or file]"
allowed-tools: Read, Grep, Glob, Bash(git status*), Bash(git diff*), Bash(git log*), Bash(git show*), Bash(git merge-base*)
---

Explain the changes in $ARGUMENTS. Default: the uncommitted changes against
`HEAD`, new files included. A slice ID means the slice branch against the main
branch; a task ID means the commits with `Refs: <id>`. Read-only.

1. Find the diff and read it with the surrounding code. State its purpose in
   two sentences, tied to the slice and the spec IDs it serves.
2. Walk the parts in a sensible order (data, rules, interfaces, screens): what
   each does in plain language, why it is written this way, what it relies on.
3. For the riskiest parts answer: empty or invalid input; failure of the
   network or an external system midway; two simultaneous requests; where a
   secret could leak; which test protects the behavior.
4. Point out what is surprising: code outside the slice, rules duplicated
   outside their layer, comments against the code standards, tests that cover
   only the main path.
5. End with a short checklist: what to read first and what to try by hand.

Explain what is in the code, not what you assume; say "not clear from the
code" when it is not. Reply in the conversation language.

When `tutorial: true` is set in `spekko/config.local.yaml` or
`spekko/config.yaml`, also follow `${CLAUDE_PLUGIN_ROOT}/reference/tutorial.md`.
With `experience.version: simplified`, follow
`${CLAUDE_PLUGIN_ROOT}/reference/experience.md`.
