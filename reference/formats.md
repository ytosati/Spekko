# Formats

What Spekko keeps in a project lives under `spekko/`. Git holds the state of
the work: an open branch is work in progress, its plan commit is the plan, and
a merge into the main branch is a finished delivery. No file repeats it.

```
spekko/
  config.yaml          mode, critical areas, commands, areas, limits
  config.local.yaml    personal values (not committed)
  constitution.md      the stack and the rules every change respects
  product.md           goal, users, out of scope, and the deliveries
  context.md           existing projects: a one-page map (/spekko:map)
  decisions.md         decisions that are costly to change (from the first one),
                       or one line that points to the log the project already has
  specs/<name>.md      rules of the critical areas (from the first one)
  standards/code.md    code standards
  bin/spekko-lint.sh   the structural check of the specs
```

## Deliveries

In `spekko/product.md`, one ordered list. Each is something a person can see
working. Only the next one or two need detail.

```markdown
- [x] A long link becomes a short one that redirects
- [ ] A person picks the short code
- [ ] A person sees how many times a link was opened
```

The branch that delivers an item ticks it, so on the main branch a tick means
delivered. Group long lists with `###` headings.

## Specs: the rules that must not break

A spec holds the rules of a critical area: who may do what, money, personal
data, contracts others depend on. Everything else is described by its tests
and by the code. A rule is written when a delivery first adds or changes it.

```markdown
# Accounts

Prefix: AUTH · Status: active

## Purpose
One paragraph: what this lets a person do.

## Rules
- AUTH-R3: An account is locked after five failed sign-ins.

## Acceptance criteria
- AUTH-AC7 (AUTH-R3): Given four failures, when the fifth fails, then the account is locked.
```

- **Status:** `draft` while the plan is not built, `active`, or `as-is`
  (observed in existing code).
- **IDs** are stable: the prefix has 2 to 5 uppercase letters and is unique; a
  new item takes the next free number; a removed one reads `Removed.` and its
  number is never reused.
- **Every criterion becomes a test** that cites its ID in the name or
  docstring (`test_auth_ac7_fifth_failure_locks`).
- Rules describe behavior, not solutions: no table names, routes or libraries,
  unless they are a public contract.
- `[AS-IS]` marks behavior observed and not confirmed as intended; `[DECIDE]`
  marks an open question. Both are settled in the plan that touches them.
- A spec over `limits.spec_max_lines` becomes a folder, `specs/<name>/`, with
  the same prefix.

### Metric criteria (ai pack)

```
- IRRIG-AC4 (IRRIG-R2): metric recall >= 0.85 on eval "harvest-2025-val"
```

Grammar: `metric <name> <op> <threshold> on eval "<dataset id>"`; `<op>` is
`>=`, `<=`, `>`, `<` or `==`; the dataset is declared under `tracked.datasets`.
Details: [`packs/ai.md`](packs/ai.md).

## Structural check

`spekko-lint` checks what needs no judgment, before saving and in CI.

Errors: an ID defined twice, or with a prefix other than its file's; a prefix
used by two specs; a citation of an ID that does not exist; a metric criterion
that breaks the grammar or names an undeclared evaluation set.

Warnings: a rule or criterion of an `active` spec that no test or evaluation
cites (work is not saved with one of its own); a citation of a removed ID; a spec over its size.

With `existing_spec` in the config, it also reads a spec from before Spekko, with
rules written as `- ABC-12: text` and criteria as `- XYZ-3 (ABC-12): text`, and
gives one warning with the ones that no test and no manual check cites.

Only prefixes the specs declare are checked. In projects that used the earlier
flow, it still checks the files under `spekko/slices/`.
