# Git standards

Applies to people and agents.

## Commits

Conventional Commits: `type(scope): description`.

| Type | Use |
|---|---|
| `feat` | new functionality |
| `fix` | bug fix |
| `refactor` | internal change without behavior change |
| `perf` | performance improvement |
| `docs` | documentation and specifications |
| `test` | automated tests |
| `chore` | maintenance, dependencies, configuration, tooling |
| `ci` | CI/CD pipelines |

- Subject in the imperative, up to 72 characters, no trailing period.
- Scope when it adds clarity (an area or capability: `api`, `auth`).
- Body, when needed, explains why rather than what.
- Footer cites the task (`Refs: S4-T2`) or the slice (`Refs: S4`).
- Breaking changes use `!` and a `BREAKING CHANGE:` footer.
- One logical change per commit. No generic messages ("update", "wip").
- Stage files by name; never `git add .`, `git add -A` or `git add --all`.
- Never commit secrets, credentials or files under protected paths.

Example:

    feat(auth): lock an account after five failed sign-ins

    Refs: S4-T2

## Branches

| Prefix | Use |
|---|---|
| `slice/` | one branch per slice: `slice/s4-account-lock` |
| `feat/`, `fix/`, `refactor/`, `chore/` | work outside slices |

- English, lowercase kebab-case, short.
- Tasks have no branches of their own: they are commits on the slice branch.
- A branch starts from an updated main branch with a clean working tree.
- Branches are short-lived: a slice merges within days.

## Protection

- Nothing is committed, merged or rebased on the main branch directly; it
  changes only through a merged slice or work branch.
- No force-push, no history rewrite on shared branches, no branch deletion
  without the maintainer.
- Merging into the main branch is the maintainer's decision, after the gate
  passes and the demo is accepted.
- Uncommitted work is never discarded.

## Pull requests

Title in the commit format. Body: what and why, the slice and capability IDs,
how to run the demo, the assumptions taken, and the risks.

## Versioning

Semantic Versioning (`MAJOR.MINOR.PATCH`). A release tag is `v` followed by the
version. The version changes in the commit that prepares the release.
