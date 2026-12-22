# Pack: delivery

For software shipped as services or containers, with CI/CD and releases.
Enable it with `delivery` under `packs:`.

## Configuration

- `commands.build` (slow gate): the release build, for example
  `docker build -t app:check .`.
- `commands.smoke` (slow gate): the built artifact starts and answers, for
  example `docker compose up -d --wait` followed by a request to the health
  endpoint, then `docker compose down`.
- `commands.e2e` (slow gate): end-to-end tests against the running system.

## Rules the pack adds

- Configuration comes from the environment; the same artifact runs in every
  environment.
- Container images: pinned base images, multi-stage builds, a non-root user,
  a health check, a `.dockerignore`, and no secret in any layer.
- CI runs the fast gate on every push and the slow gate, without paid
  evaluations, on every pull request,
  plus the audit commands when the security pack is enabled; the main branch
  is protected and requires CI.
- Releases follow Semantic Versioning with a changelog entry and a tag; CI/CD
  deploys from the tag or the merge, not from a laptop.
- Migrations run as a step of the deploy, before the new version serves.
- Work with release risk states how to roll back.
- The agent never deploys to production, and asks before deploying anywhere
  else. When merging into the main branch deploys, saving stops and asks,
  whatever the size and the mode.

## Steps

- **init:** detect Dockerfiles, compose files, CI workflows and release
  scripts; set the build, smoke and e2e commands; write the CI workflow
  from `${CLAUDE_PLUGIN_ROOT}/templates/ci/github-actions.yml` (or its
  equivalent for the hosting the remote uses). A workflow the project already
  has stays: add only what it does not run. Leave out a command that already
  fails until its fix, which puts it back. Recommend branch protection on the
  main branch.
- **plan:** name changes to configuration, infrastructure or the release
  process; add a rollback note when the release is risky.
- **build:** infrastructure files are code: same gate, same review.
- **show:** `commands.build`, `commands.smoke` and `commands.e2e` in the slow
  gate; for `api` and `service` demos, walk the demo against the built
  artifact when possible.
- **review:** Dockerfile and CI rules above; secrets in CI only through the
  hosting's secret store; workflow permissions as narrow as possible.
- **save:** CI is green on the pull request (`gh pr checks` or the hosting's
  equivalent), or fails only in what is listed as already failing, before the
  work is reported as ready to merge.
