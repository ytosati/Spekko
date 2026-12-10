---
name: quick
description: Fast lane for small work outside slices - a bug fix, a tweak, a dependency or tooling change - with a spec check, the automatic gate, a commit on its own branch and a pull request. Use when the maintainer asks for a small fix or change that does not need a slice.
disable-model-invocation: true
argument-hint: "[what to change, free text] [--guided | --recommended | --auto]"
---

Make a small change: $ARGUMENTS. Follow
`${CLAUDE_PLUGIN_ROOT}/reference/operating-rules.md`, the control level in
`${CLAUDE_PLUGIN_ROOT}/reference/control.md` and
`${CLAUDE_PLUGIN_ROOT}/reference/git.md`. At `guided`, show the plan (files,
spec IDs, test) after step 2 and wait.

## Fits the fast lane when

- it touches a few files in one or two areas;
- it adds no capability a person would demo (that is a slice);
- it is not in a critical area, or it is a fix with a clear test.

Otherwise say why and offer `/spekko:shape`.

## Steps

1. `git status`: clean tree. Create `<type>/<kebab-description>` from the
   updated main branch (fix, chore, refactor, perf, docs), unless the change
   belongs to the slice branch currently being built: then commit it there
   with `Refs: S<n>`.
2. **Spec check.** Search the specs for the behavior. A fix that restores a
   rule: cite it. A change of behavior: edit the rule in the same commit. A bug
   no rule describes: add the rule or acceptance criterion it reveals.
3. **Test.** A fix gets a test that fails before it and passes after, citing
   the rule ID when there is one.
4. Make the change, run the gate for the touched areas (at most
   `limits.fix_rounds` rounds), commit and push per autonomy.
5. Open the pull request (or propose it with autonomy below `push`); without
   a remote, the merge hand-off of the git reference.
6. Report in two or three lines: what changed, the test, the PR.
