# The Spekko method

Asking an AI for code is fast, and for a small change it is often enough. It
stops being enough when the next change breaks the last one, when nobody knows
what was decided along the way, and when the code to read grows faster than
anyone can read it.

Writing full specifications first solves some of that and brings a new problem:
every change, small or large, pays for the same ceremony.

Spekko keeps the speed of asking and adds only what protects the result. The
amount of process comes from one question: **what would a mistake cost here?**

The rules the skills follow are in [`reference/`](../reference/).

## Principles

1. **Risk decides the process, not the size of the project.** A text change and
   a payment rule in the same product get different treatment.
2. **Small requests stay fast.** If a one-line fix feels slower than without
   Spekko, Spekko is wrong.
3. **Every delivery is something a person can see working.** It crosses every
   layer it needs and ends with a demo in the running system.
4. **Machines check what machines can.** Tests, type checks, a guard hook and an
   independent review stop defects. People are asked only for judgment.
5. **Review once, deeply.** One review at the end, over the code and the
   decisions, instead of many shallow ones along the way.
6. **Write down only what must not break.** Rules about access, money, personal
   data and contracts live in a spec. Everything else is described by its tests
   and its code, which cannot go out of date.
7. **Git is the state.** A branch is work in progress, its first commit is the
   plan, a merge is a delivery. No status file to keep in step, and any
   conversation can be cleared once its delivery is saved.

## One way in

Every request goes through `/spekko:do`, typed or in plain words. Spekko sizes
it, says the size and the reason in one line, and follows that path:

```
             ┌─ small ────────────▶ build ───────────────────────▶ save
 request ────┼─ medium ───▶ plan ─▶ build ─▶ review ─▶ demo ─────▶ save
             └─ critical ─▶ plan ─▶ rules and tests ─▶ build ─▶ review ─▶ demo ─▶ save
                              │                                  │
                         you approve                        you accept
```

| Size | When | What happens |
|---|---|---|
| **small** | easy to undo, in one place, nothing to agree on first | a test when it is a fix or a behavior, the change, the gate, saved |
| **medium** | new behavior, or a change in several places | a plan of up to 15 lines, the build, one review, a demo |
| **critical** | a critical area, data people depend on, a contract others use, or something that cannot be undone | the same, with the rules written in a spec and the tests before the code |

You may raise the size, or lower a medium to small. A critical is never
lowered. "Just do it" skips the stop at the plan of a medium.

Tests follow the size too. Each commit runs the tests of what it changed. A
medium or a critical is only saved after the whole suite passed on it. A small
change leaves the whole suite to the CI, when the CI runs it, so a slow suite does
not make a small change slow.

## The two moments that are yours

**The plan.** It says what a person will be able to do, how you will see it,
what is left out, and at most three questions. It lives in the conversation and,
once approved, in the first commit of the branch.

**The demo.** The agent has already started the system and walked every step.
You receive the review summary, how to open it, what to see in each step, and how
it was done: the size, the agents called or not, and why. Accept it, or send
notes: they are applied as one batch.

Between the two, the agent does not stop, except for what it must never decide
alone: breaking a rule of the constitution, an action that cannot be undone or
that leaves the project, spending money, or a gate that keeps failing.

## The review

Reading generated code, and finding the decisions buried in it, is the slowest
thing left for a person. So the review has one job: to make that reading short.

One agent, which did not build the change, reads the whole of it once:

- **the decisions**, including the ones nobody recorded: what is stored, who can
  see it, what happens on failure, what was read in one of two possible ways;
- **the code**, against the plan, the rules, security, data, and what worked
  before;
- **the proof**: whether each important test would fail if its rule broke.

Every finding is confirmed before it is reported. Real problems are fixed and
checked again before you see anything. What reaches you is a verdict, **at most
three decisions** to answer, **at most three places** worth reading, and what
could not be checked. Details: [`reference/review.md`](../reference/review.md).

There is no review per step, and none for a small change: more reviews find less
each, and cost the attention they are meant to save.

## Two modes

The guarantees are the same. The mode changes how Spekko speaks, what it asks
and who merges ([`reference/modes.md`](../reference/modes.md)):

- **`result`**, for someone who wants the product and does not work with the
  code: everyday words, decisions told by what they change for people, Git kept
  out of sight. "Looks good" saves; "go back" undoes.
- **`code`**, for someone who develops: files, contracts, alternatives, places
  to read, pull requests. Merging is always yours.

The mode is personal: two people can work on the same project, each in their
own.

## New and existing projects

They start differently and then follow the same path.

| | New project | Existing project |
|---|---|---|
| **Start** | a short talk: what it is and for whom | a one-page map, with the commands tested |
| **First step** | the thinnest version that already runs, with tests | tests that pin today's behavior, only where the change touches |
| **Written rules** | when a critical area appears | for the critical rules the change touches |
| **Conventions** | Spekko proposes them | the project's own win |

In an existing project, setup also lists what already failed before Spekko: a
test, a vulnerable dependency. Each fix enters the list of deliveries, small when
it can be, and is not held against the first one. What fails later is not added
to that list without your yes.

There is no phase to "document everything" and none to specify the whole
product. The list of deliveries in `spekko/product.md` is one line each, and is
revised after every delivery with what was learned.

## Compared with asking an AI directly

| What goes wrong | What Spekko does |
|---|---|
| A change breaks what worked | tests before every save; in existing code, today's behavior is pinned first |
| Nobody knows what the AI decided | the review finds the decisions and brings the ones that matter |
| There is too much code to read | at most three places to read |
| There is no way back | every delivery is one merge, and undoing it is one request, tried first on a copy of your data |
| The AI goes off in another direction | a plan of 15 lines before anything that is not small |
| "Done" that does not run | the agent walks the demo before you do |
| It becomes slow | a small request skips all of it |

These are the reasons behind the design, not measured results. To see what the
method is worth in your project, do a few similar tasks with and without it and
compare time, your interruptions and the defects found later.

## Packs

What only some projects need comes in packs. `/spekko:init` turns on the ones it
detects, and a pack that is off adds nothing.

| Pack | Adds |
|---|---|
| [`ai`](../reference/packs/ai.md) | criteria that are metrics, an evaluation gate, a demo with before and after, versioned datasets and prompts |
| [`security`](../reference/packs/security.md) | misuse turned into rules, audits, a security checklist in the review |
| [`data`](../reference/packs/data.md) | a migration with every change of the model, expand and contract, upgrade tests |
| [`delivery`](../reference/packs/delivery.md) | CI with both gates, build and smoke tests, a way to roll back |

## Related work

| Method | Taken | Left out |
|---|---|---|
| [OpenSpec](https://openspec.dev/) | rules kept as the source of truth; existing code first | a spec for every capability |
| [GitHub Spec Kit](https://github.com/github/spec-kit) | a constitution every plan respects | separate documents for each step of a feature |
| [BMad Method](https://github.com/bmad-code-org/bmad-method) | depth that scales with the stakes; a size budget | tickets, epics and a cast of personas |
| [GAAI](https://github.com/digipulse-engineering/GAAI-framework) | a structural check with no AI in it | a daemon and a memory in several categories |
