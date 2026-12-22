# Git procedure

Git holds the state of the work, so nothing else has to: the branch is the
work in progress, its first commit is the plan, the merge is the delivery.

Never, in either mode: force-push, rewrite history, commit on the main branch,
delete a branch that is not merged, `git add .` or `-A`. The guard hook blocks
most of these.

## Branch

1. The tree must be clean. If it is not, stop and ask; never discard work.
2. From the updated main branch (`git switch <main>`, `git pull --ff-only` when
   there is a remote), create `<type>/<kebab-name>`: `feat`, `fix`, `refactor`,
   `perf`, `docs` or `chore`. While the setup is not merged, start from its
   branch. Switch in a command of its own: the guard looks at the branch before
   the command runs.

## The plan commit

Medium and critical work starts with the approved plan, so that any session
can resume it:

```
git commit --allow-empty -m "chore(plan): <the result>" -m "<the plan>"
```

A critical commits its spec here (`docs(spec): <the result>`), with the plan in
the body.

The plan commit is found by its subject, since a branch may start from another
that is not merged.

## Unfinished branches

A branch is unfinished when it is not merged into the main one, has no pull
request open or merged (`gh pr list --state all --head <branch>`), and was not
set aside. Without a remote, two kinds only wait for the merge: one whose
delivery is ticked, and one with no plan commit (a setup, a map, a small change)
and nothing left to commit. To set one aside, commit what there is and rename
it: `git branch -m set-aside/<name>`. Look only at local branches, and resume
one of `set-aside/` only when the maintainer names it.

## The review commit

Before the result is shown, and again after each batch of notes, record what was
reviewed, so that any session can tell work that waits for an answer from work
still being built:

```
git commit --allow-empty -m "chore(review): <verdict>" -m "<the review summary>"
```

## Commits

- One logical change each. Stage files by name. Check the staged diff for
  secrets and protected paths.
- Conventional Commits, in `language.artifacts`: `type(scope): description`,
  imperative, up to 72 characters. The body says why, and carries the
  `Decision:` lines.
- With a remote, push the branch after each step (`git push -u origin
  <branch>`). When it is behind its remote, stop and report.

## Size

`git diff --shortstat <main>...HEAD -- . ':(exclude,glob)<pattern>' ...`, one
exclude per `limits.size_exclude` pattern, against `limits.max_changed_lines`.

## Save

The body of the pull request has: what a person can do now, the review summary,
the decisions, and how to see it. Without a remote, the plan and review commits
already say it. A small needs only its commit message.

**First, when the main branch moved** since the branch started, bring it in on
the work branch: `git merge --no-edit <main>`, solve the conflicts there, and run
the fast gate again. The merge into the main branch then has no conflict. If one
appears anyway, `git merge --abort` and do this step.

**In `code` mode** the maintainer merges.

- With a remote, open the pull request (`gh pr create`; without `gh`, give the
  compare link). A small request that follows another uses the open one.
- Without a remote, give the commands that merge, with the real names:

  ```
  git switch main
  git merge --no-ff feat/short-code
  ```

**In `result` mode** the acceptance of the demo, or the request itself when it
is small, authorizes saving.

- Without a remote, run the same two commands, one at a time, as
  `git merge --no-ff --no-edit <branch>`. The guard allows exactly this form.
- With a remote, open the pull request, wait for its checks
  (`gh pr checks --watch`) and merge it with exactly
  `gh pr merge --merge <number>`, then update the main branch.
- A small is reported before the wait: done, and saved as soon as the checks pass.
- "No checks reported" is not a failure. With a workflow that runs on pull
  requests, wait a little and look again; without one, the gate you ran is the
  check.
- When a check fails, fix it first. When all that fails in it is listed as
  already failing, say so and go on. When merging is refused, or `gh` is
  missing, say who must act and exactly what to click.

## Undo

- **Work not saved yet:** set the branch aside and switch to the main one. The
  branch stays, so nothing is lost.
- **A saved delivery:** find its merge (`git log --first-parent <main>`),
  create `fix/undo-<name>` from the main branch, run
  `git revert --no-edit -m 1 <merge>` (without `-m 1` when it is a single
  commit), run the gate, and save as the mode says.
- **Data written since** is not undone with the code, and the earlier version
  may not be able to read it. Before saving the undo, run that version on a copy
  of the current data. When it fails or loses something, add the conversion on
  the same branch, or say what would be lost and ask.

## Without a remote

`git remote` lists nothing: the project lives only on this computer. Skip every
fetch, pull, push and pull request. Say it once at setup and once at the first
delivery, with the way out: create an empty repository at a host such as
GitHub, then `git remote add origin <url>` and `git push -u origin <main>`.
Creating the account and the repository and running that push are the
maintainer's actions, in their own terminal: the guard keeps the agent from
pushing the main branch.
