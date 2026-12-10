# Examples

What Spekko looks like in practice, from the first command to a merged slice,
for seven kinds of project. The excerpts are shortened. The exact formats are in
[`reference/formats.md`](../reference/formats.md).

| Example | Kind | Preset and packs |
|---|---|---|
| [Quick start: a link shortener](#quick-start-a-link-shortener) | greenfield | `product` |
| [A study project: questions over your notes (RAG)](#greenfield-a-study-project-with-rag) | greenfield | `personal` + `ai` |
| [A commercial SaaS: a team task tracker](#greenfield-a-commercial-saas) | greenfield | `commercial` (`security`, `data`, `delivery`) |
| [A command-line tool](#greenfield-a-command-line-tool) | greenfield | `personal` or `product` |
| [A legacy REST API with no specs](#brownfield-a-legacy-rest-api) | brownfield | `product` or `commercial` |
| [An LLM feature in an existing app](#brownfield-an-llm-feature-in-an-existing-app) | brownfield | adds `ai` later |
| [A project with one large spec](#brownfield-a-project-with-one-large-spec) | brownfield | any |

---

## Quick start: a link shortener

A new repository with nothing but a README. The goal: people paste a long link
and get a short one.

### 1. Set up

```
/spekko:init
```

Spekko finds an empty repository and opens with a short orientation: what
the setup writes, that each question has a recommended answer, and that
everything can be changed later. Before the first question it shows what
each preset means:

```
Preset      In plain words                                           Choose it when
personal    the lightest process: agree on a plan, try the result;  something for yourself,
            each demo explains how it works                         learning, small tools
product     the agent follows its recommendations and stops for     a product under development
            your approval of each plan and each demo
commercial  strict checks, security, data and delivery rules, CI;   users, payments, personal data,
            the agent asks before each push                         deploys
```

Then one round of questions:

```
1. Preset: product (recommended: the repository is new, with no deploy files or users yet).
   Or personal, commercial, or custom (choose profile, control and Git autonomy one by one).
2. Stack: none detected. Which languages and frameworks?        → TypeScript, Fastify, SQLite
3. Version: complete (every option, full detail) or simplified (one or two questions,
   everyday words; keep git, code or advanced if you like)? Tutorial?       → complete, yes
4. The goal in two sentences, the users, and what is out of scope.
```

It writes `spekko/`, adds a block to `CLAUDE.md`, sets the permissions,
commits everything on `chore/setup-spekko` and proposes the pull request.
Because the tutorial is on, it ends with a short tour:

```
Tutorial
- Created: spekko/product.md (goal and scope), constitution.md (rules that never bend),
  roadmap.md (milestones, Now / Next / Later / Done), config.yaml (how Spekko works here) …
- Read first: product.md and constitution.md. Correct anything that is off.
- The loop: Shape ▸ G1 · Build · Prove · G2 · Close
- Next: merge the setup pull request, then run /spekko:shape. The first slice is a
  walking skeleton: POST /links returns a code, GET /<code> redirects.
```

Merge it. The roadmap now has its first milestone and the route that leads
to it, with no tasks yet:

```markdown
## Milestones
- M1 Short links — active — exit: a person shortens a link, shares it and sees how often it was opened
  Route (provisional; tasks come from /spekko:shape):
  - [ ] S1 Walking skeleton — a long link becomes a short one that redirects — `/spekko:shape`
  - [ ] S2 Custom codes — a person picks the short code — `/spekko:shape custom codes`
  - [ ] S3 Click count — a person sees how many times a link was opened — `/spekko:shape click count`
## Next
- S1 Walking skeleton (M1)
- S2 Custom codes (M1)
```

The route is the guide: `/spekko:shape` with no idea takes its first open
item, and each close revises the rest.

### 2. Shape the first slice

```
/spekko:shape
```

The first slice of a new project is a walking skeleton: the thinnest path
through the real stack, with the tests and CI already running. Spekko creates
the branch `slice/s1-walking-skeleton`, writes the slice file and the first
spec, and shows the plan:

```markdown
# S1: Walking skeleton

Status: shaping · Branch: slice/s1-walking-skeleton · Capabilities: LINK

## Goal
A long link becomes a short one that redirects, end to end.

## Demo
POST /links with a URL returns a short code; GET /<code> redirects to the URL.

## Spec delta
### ADDED
- LINK-R1, LINK-AC1 (specs/links.md): a valid URL gets a short code
- LINK-R2, LINK-AC2 (specs/links.md): a short code redirects to its URL

## Tasks
### Lane: api
- [ ] S1-T1: project, test runner and CI — Covers: none (chore) — Done when: `npm test` passes in CI
- [ ] S1-T2: create a short link — Covers: LINK-AC1 — Done when: the test passes
- [ ] S1-T3: redirect — Covers: LINK-AC2 — Done when: the test passes
```

The spec it started, `spekko/specs/links.md`:

```markdown
# Links

Prefix: LINK · Status: draft · Owner area: api

## Rules
- LINK-R1: A valid http or https URL gets a short code of 7 characters.
- LINK-R2: Visiting a short code redirects to its URL.

## Acceptance criteria
- LINK-AC1 (LINK-R1): Given "https://example.com/a/long/path", when it is shortened, then a 7-character code is returned.
- LINK-AC2 (LINK-R2): Given a saved code, when it is visited, then the answer is a redirect to its URL.
```

Approve it with "ok", or correct it in plain words ("codes should be 6
characters"). Only what changed is shown again.

### 3. Build and prove

```
/spekko:build
```

The agent builds each task and runs the fast gate (tests, type check, lint)
before each commit, with a footer such as `Refs: S1-T2`, and pushes the slice
branch. Then it reviews the whole slice, starts the server, calls the API
itself and hands you a demo guide:

```
Demo guide, S1 Walking skeleton
1. npm run dev
2. curl -X POST localhost:3000/links -d '{"url":"https://example.com/a/long/path"}'
   → {"code":"k3J9aQz"}
3. curl -i localhost:3000/k3J9aQz   → 302, Location: https://example.com/a/long/path
Decisions taken: [ASSUMED] codes use letters and digits only.
```

### 4. Accept or adjust, then close

Try it. If something is off, send all your notes at once:

```
/spekko:adjust an invalid URL should answer 400 with a message, not 500
```

When it is right:

```
/spekko:close
```

The specs are reconciled with what was built, the tests are traced to their
IDs, `spekko-lint` checks the structure, S1 is ticked in the route and the
rest is revised with what was learned, and the pull request is opened. Merge
it. The next `/spekko:shape` records S1 as done and takes S2, the next item of
the route.

The walking skeleton touches every layer at once, so its shape may have
carried its own budget: `Budget: 900 lines — first route, storage, CI and
test setup in one slice`, approved at G1 like the rest of the plan. Later
slices stay under the default 600 reviewable lines (lockfiles do not count).

---

## Greenfield: a study project with RAG

A personal project to learn retrieval-augmented generation: ask questions
about your own Markdown notes and get answers with sources. The repository
has a `pyproject.toml` that names `llama-index` and `openai`.

### Setup

`/spekko:init` detects an LLM project and proposes the `personal` preset with the
`ai` pack:

```
1. Preset: personal (lite process, demo guides explain how the code works). OK?  → yes, with control auto
2. ai pack detected (llama-index, openai). Evaluation command? It calls a paid API: ask before each run?
3. Demo kind: model (metrics before and after) or cli?
4. Raw data to protect from the agent?                          → data/raw/
```

The parts of `spekko/config.yaml` that matter here:

```yaml
project:
  preset: personal
packs:
  - ai
profile: lite
control:
  level: auto
  ask_on:
    - paid-eval
commands:
  test:
    - "pytest -q"
  eval:
    - run: "python -m evals.run --suite notes-qa"
      paid: true
demo:
  kind: model
prove:
  explain: true
protected_paths:
  - .env
  - data/raw/
evals:
  paths: [evals/]
  report: evals/report.json
tracked:
  datasets:
    - id: notes-qa-v1
      path: evals/notes-qa-v1.jsonl
      version: "sha256:..."
  prompts:
    - id: answer
      path: prompts/answer.md
      version: "sha256:..."
```

### Slices

- **S1, walking skeleton:** `notes ask "what is a vector store?"` prints an
  answer and the note it came from. It is checked with a plain
  Given/When/Then criterion, without metrics yet.
- **S2, measure retrieval:** the behavior is now measured, so the criteria
  are metrics on a declared evaluation set:

```markdown
- NOTES-AC3 (NOTES-R2): metric recall@5 >= 0.80 on eval "notes-qa-v1"
- NOTES-AC4 (NOTES-R3): metric faithfulness >= 0.85 on eval "notes-qa-v1"
```

Since control is `auto`, `/spekko:shape` approves its own plan and goes
straight into the build; add `--guided` to a run when you want to review a
plan first. The evaluation is a slow gate: it runs at Prove and
at Close, never per commit. Because it is paid, Spekko asks once before
running it. The results are kept in the slice file:

```markdown
## Eval results
| Run | AC | Metric | Value | Threshold | Result | Dataset version | Date |
|---|---|---|---|---|---|---|---|
| prove-1 | NOTES-AC3 | recall@5 | 0.72 | 0.80 | fail | sha256:9f2c… | 2026-12-10 |
| prove-2 | NOTES-AC3 | recall@5 | 0.83 | 0.80 | pass | sha256:9f2c… | 2026-12-10 |
| prove-2 | NOTES-AC4 | faithfulness | 0.88 | 0.85 | pass | sha256:9f2c… | 2026-12-10 |
```

Between the two runs, the agent changed the chunk size and added a reranker,
and recorded both under "Decisions taken". If the metric were still below the
threshold after `limits.eval_rounds` attempts, it would stop and show the
results. It never lowers a threshold or changes the evaluation set to pass.

Because `prove.explain` is on, the demo guide ends with a "How it works"
section: the path a question takes (embed, retrieve the top 5 chunks, rerank,
prompt, answer), what recall@5 and faithfulness measure, and which files to
read.

---

## Greenfield: a commercial SaaS

A task tracker for teams, sold by subscription: Next.js, PostgreSQL with
Prisma, authentication, Docker and GitHub Actions.

### Setup

`/spekko:init` finds authentication, migrations and a Dockerfile, and proposes
`commercial`:

- `strict` profile, `recommended` control, `commit` autonomy (it commits, and
  asks before each push);
- the `security`, `data` and `delivery` packs;
- `paid-eval`, `deploy` and `destructive-migration` in `control.ask_on`;
- a CI workflow with the fast gate on every push and the slow gate
  (e2e, audit, build, smoke) on every pull request;
- critical areas: `auth`, `billing`, `permissions`.

### A slice in a critical area

`/spekko:shape teams can share a project with another team` gives a slice
that touches `permissions`, so the security pack adds a "Threats" section.
Each abuse case becomes an acceptance criterion:

```markdown
## Threats
- A member of team B guesses the ID of a project of team A → PROJ-AC7
- A viewer tries to change a shared project → PROJ-AC8

## Spec delta
### ADDED
- PROJ-R5 (specs/projects.md): a project can be shared with another team, read-only or read-write
- PROJ-AC7 (PROJ-R5): Given a project not shared with team B, when a member of B requests it, then the answer is not found
- PROJ-AC8 (PROJ-R5): Given a read-only share, when a member of B edits a task, then the answer is forbidden
### MODIFIED
- PROJ-R2 (specs/projects.md): a project's members now include the teams it is shared with

## Constitution check
- "Every query is scoped by tenant": kept, sharing adds an explicit join table, never a bypass.
```

The data pack makes the migration part of the slice: a new `project_shares`
table, with a migration created by the same task, and a migrations check in
the fast gate. Renaming a live column would use expand and contract, across
two slices.

During the build, tests come first in the critical area: `qa` writes the
failing tests for PROJ-AC7 and PROJ-AC8 before the implementer writes the
code. At Prove, the slow gate runs e2e, `npm audit` and a secret scan, the
release build and a smoke test of the container. At Close, `/spekko:sweep`
checks the critical areas, and the agent asks before pushing.

Deploying stays with CI/CD and people: Spekko never deploys to production.

---

## Greenfield: a command-line tool

A small Go tool that renames photos by the date they were taken. The `personal`
preset fits a weekend project, and `product` fits a tool that others will
install. Either way, the demo is a terminal session:

```yaml
demo:
  kind: cli
```

```
Demo guide, S2 Dry run
1. go run . --dry-run ./testdata/photos
   → 2023-07-14_1032.jpg ← IMG_0042.jpg   (12 files, nothing changed)
2. go run . ./testdata/photos
   → 12 files renamed
```

With the `lite` profile there is no separate spec review or architecture
step, and the slice file stays at a page.

---

## Brownfield: a legacy REST API

An Express API that is six years old, with 40 endpoints, few tests, and no
documentation of its rules. The goal: change it safely, starting now, without
documenting everything first.

### 1. Set up and map

```
/spekko:init
/spekko:map
```

`init` detects an existing code base, reads the test and lint scripts from
`package.json`, and moves rules already written in `CLAUDE.md` or
`CONTRIBUTING.md` into the constitution, with your agreement.

`map` runs one mapper per area, verifies each command by running it, and
writes `spekko/context.md`: the stack, the layout, the commands that work and
how long they take, the conventions, and the hotspots. It also writes a list
of capabilities in `spekko/product.md`, with status `as-is`. No detailed spec
is written yet:

```markdown
| Prefix | Capability | Spec | Status |
|---|---|---|---|
| ORD | Orders | — | as-is |
| PAY | Payments | — | as-is |
| CUST | Customers | — | as-is |
```

### 2. The first change is a slice

```
/spekko:shape customers can cancel an order within 24 hours
```

Orders have no spec, so the shape first writes a short as-is spec of only
the behavior the change touches. Each rule is read from the code and marked
`[AS-IS]` until you confirm it is intended:

```markdown
- ORD-R1 [AS-IS]: An order moves from "pending" to "paid" when the payment is confirmed.
- ORD-R2 [AS-IS]: A paid order cannot be edited.
```

Payments are a critical area, so before anything changes, `qa` writes
characterization tests that pin down today's behavior. A test that breaks
later shows a behavior that changed by accident.

The slice then adds the new rule (`ORD-R3`: cancel within 24 hours, refund
through the payment provider) and its criteria, and goes through build,
prove and close like any other slice. The rest of the system stays
unspecified until a slice touches it.

### 3. Small fixes

```
/spekko:quick the /customers search ignores accents
```

The quick path searches the specs for the behavior. If no rule covers the bug,
it adds the rule the bug reveals. It writes a test that fails, fixes the code,
commits on `fix/customer-search-accents` and opens a pull request.

---

## Brownfield: an LLM feature in an existing app

A support app already uses Spekko with the `product` preset. The next feature
suggests replies to customer tickets with an LLM. Tickets contain personal
data.

### Enable the ai pack

Edit `spekko/config.yaml` (or run `/spekko:init upgrade` first, to add any
keys the project lacks):

```yaml
packs:
  - ai
control:
  ask_on:
    - paid-eval
    - tracked-artifact
commands:
  eval:
    - run: "python -m evals.suggest --set data/tickets-eval/"
      paid: true
protected_paths:
  - data/tickets-raw/
  - data/tickets-eval/
evals:
  report: evals/out/report.json
  show_examples: false        # examples would expose customer data
tracked:
  datasets:
    - id: tickets-eval-2026q4
      path: data/tickets-eval/
      version: "sha256:..."
  prompts:
    - id: suggest-reply
      path: prompts/suggest_reply.md
      version: "sha256:..."
```

The agent never reads the protected ticket data. The evaluation command reads
it, and the guard hook allows that command only because it exactly matches an
entry of `commands.eval`. A command that only computes a hash may also name a
protected path, because it never prints the content.

### The slice

```markdown
- SUPP-AC5 (SUPP-R4): metric acceptance_rate >= 0.6 on eval "tickets-eval-2026q4"
- SUPP-AC6 (SUPP-R5): metric pii_leak_rate == 0 on eval "tickets-eval-2026q4"
- SUPP-AC7 (SUPP-R6): metric p95_latency_ms <= 2500 on eval "tickets-eval-2026q4"
```

The prompt file is tracked, so changing it is a change of behavior: it is
listed under "Tracked artifacts" in the spec delta, it is reviewed like code
(for example, for untrusted ticket text injected into the prompt), and
`tracked-artifact` in `ask_on` makes the agent ask before changing it. At
Close, the hashes are recomputed. A tracked file that changed without being
listed is reported as drift.

At Prove, the model demo shows each metric before (the last value recorded
on the main branch) and after. With `show_examples: false`, it shows no
examples, only the metrics.

---

## Brownfield: a project with one large spec

A project that already keeps one long spec, a plan and a task list can move
over gradually. Keep the files, run `/spekko:init`, then
`/spekko:spec split <file>` to move the rules into one spec per capability,
with a mapping from the old IDs to the new ones. The steps are in
[Getting started](getting-started.md#coming-from-a-monolithic-spec).

---

## Choosing how much to steer

| Situation | Run |
|---|---|
| A risky slice, and you want to see each choice | `/spekko:shape --guided` |
| A routine slice you trust the agent with | `/spekko:shape --auto` |
| A milestone whose rules are clear, reviewed at the end | `/spekko:shape --pilot` |
| You want a pause between lanes of the build | `/spekko:build --guided` |
| Always ask before a paid evaluation, whatever the level | add `paid-eval` to `control.ask_on` |
| Commit, but you push | `git.autonomy: commit` |
| Only for you, not the team | the same keys in `spekko/config.local.yaml` |

More combinations per kind of project are in
[Customization](customization.md).
