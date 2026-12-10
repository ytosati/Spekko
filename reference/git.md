# Git procedure

The project's own rules are in `spekko/standards/git.md`; this file is the
procedure the skills follow. `git.autonomy` in the config decides what runs
without asking:

| `git.autonomy` | Commit on a slice branch | Push the slice branch |
|---|---|---|
| `push` (default) | automatic | automatic |
| `commit` | automatic | asks |
| `ask` | asks (shows message and files) | asks |

Whatever the autonomy, these always need the maintainer: merging into the main
branch (except "Merge by the agent" below), force-pushing, deleting branches,
rewriting history, tags and releases. The guard hook blocks commits, merges
and pushes on the main branch.

## Choosing the autonomy

| Autonomy | In plain words | Choose it when |
|---|---|---|
| `push` | The agent commits and pushes the slice branch; you only merge. The guard hook keeps the main branch out of reach. | most projects; the default |
| `commit` | The agent commits, and asks before each push. | a push starts paid CI runs or preview deploys, or you want to read the commits before others see them |
| `ask` | The agent asks before each commit and each push, showing the message and the files. | learning Git, or a repository with strict rules about what is committed |

## Start a slice branch

1. `git status`: the working tree must be clean. If it is not, stop and ask;
   never discard work.
2. Switch to the main branch, `git pull --ff-only`, then create
   `slice/s<n>-<kebab-name>` (pattern `git.slice_branch`).
3. Work outside slices uses `<type>/<kebab-description>` from the updated main
   branch (`/spekko:quick`).

## Commit

1. `git status` and `git diff`. The branch must not be the main branch.
2. One logical change per commit. Stage the files by name; never `git add .`,
   `git add -A` or `git add --all`.
3. Check the staged diff for secrets and for files under protected paths. Stop
   if any is found.
4. Message (Conventional Commits, in `language.artifacts`):

   ```
   type(scope): imperative description up to 72 characters

   Optional body: why, not what.

   Refs: S4-T2
   ```

   Types: `feat`, `fix`, `refactor`, `docs`, `test`, `chore`, `ci`, `perf`.
   Breaking changes use `!` and a `BREAKING CHANGE:` footer. No generic
   messages ("update", "wip").
5. With autonomy `ask`, show the message and the file list and wait.

## Push

1. `git fetch origin`. If the slice branch is behind its remote, stop and
   report; never merge or rebase automatically.
2. `git push -u origin <slice branch>`. Never force.

## Pull request

Title in the commit format. Body: what and why, the slice and its capability
IDs, how to run the demo, the decisions taken (`[ASSUMED]`), and the risks.
Use `gh pr create` when available; otherwise give the compare URL.

## Without a remote

When `git remote` lists nothing, the project lives only on this computer.
Nothing needs configuring: it is checked each time, and everything else works
the same.

- Nothing is fetched, pulled or pushed: "push per autonomy" does nothing, and
  a slice branch starts from the local main branch.
- There is no pull request. Where a skill would open one, it hands over
  instead: the body it would have written goes into the report, followed by
  the commands that merge the branch, with the real names, ready to copy, to
  run in a terminal opened in the project folder:

  ```
  git switch main
  git merge --no-ff slice/s4-name
  ```

  When the main branch has no commit yet (a repository that started empty
  before its first commit was made), it is created from the branch instead:
  `git branch main slice/s4-name`, then `git switch main`.
  Merging stays the maintainer's action. A slice is `done` once its branch
  is merged into the main branch, checked with `git branch --merged`.
- At control level `auto`, the demo guide and the `[ASSUMED]` decisions that
  would go into the pull request go into the report.
- CI does not run until there is a remote.
- The work exists only on this disk. Say so once, at setup and when the
  first slice closes, with how to connect a remote later: create an empty
  repository at a host such as GitHub, then
  `git remote add origin <url>` and `git push -u origin main`. Pull requests
  are used from then on. Creating the account or the repository is the
  maintainer's action; run `gh repo create` only when they ask.

With the simplified experience, the hand-off says "keep this version" rather
than "merge", and explains the two commands in one line each.

## Merge by the agent

`git.merge` in the config says who merges a closed slice into the main
branch:

| `git.merge` | Who merges |
|---|---|
| `maintainer` (default) | the maintainer, always |
| `agent-local` | the agent, only at control level `pilot` in a project without a remote; otherwise the maintainer |

With `agent-local`, `/spekko:close` merges after the gates passed, with
exactly these two commands, so the pilot can go on to the next slice:

```
git switch main
git merge --no-ff --no-edit slice/s4-name
```

The guard hook allows that merge on the main branch only when the config has
`git.merge: agent-local` and the repository has no remote; every other
command on the main branch stays blocked, and so do force-pushes, resets and
deletions. With a remote, the merge stays the maintainer's, through the pull
request.
