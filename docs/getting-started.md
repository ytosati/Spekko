# Getting started

## What you need

- [Claude Code](https://code.claude.com) with the Spekko plugin (see the
  [README](../README.md#quick-start)).
- Git. A GitHub account is optional: without one, Spekko keeps every version on
  your computer, and you can connect a repository later.

## 1. Set up

```
/spekko:init
```

Spekko looks at the folder first and then asks at most three questions: for a
new project, what it is and for whom; the mode, `result` or `code`; in an existing
project, what it may do without asking, such as installing the dependencies; and,
in `code` mode, whether the critical areas it found are right. Everything else
gets a default, which it tells you and you can change by asking.

- **New project:** you get a list of three to six deliveries, the first being
  the thinnest version that runs.
- **Existing project:** Spekko tests the commands it found, separates the slow
  tests, and writes a one-page map of the system, with what already fails. Each
  fix enters the list of deliveries. Your own conventions stay.

## 2. Ask

Write what you want, in your own words:

```
Spekko, let people reset their password
```

or `/spekko:do let people reset their password`. Spekko says how much process it
needs and why, and either does it or shows you a short plan first.

- **Answer the plan** in the card that comes with it, or with "ok", or say what to
  change. Questions come as cards to click, when the app has them.
- **"Just do it"**, or `--direct`, skips the stop at the plan, except when the
  change is critical.
- **Ask for nothing** (`/spekko:do`) to continue what is open, or to start the
  next delivery on the list.

## 3. Try it

You receive the decisions that need you, how to open the result, what to see, and
how Spekko did it: the size, the agents it called or not, and why. Answer in
plain words:

| You say | What happens |
|---|---|
| "looks good" | it is saved: merged in `result` mode, a pull request in `code` mode |
| "the button should be blue, and show the date" | your notes are applied together and shown again |
| "keep the first decision, change the second" | the change is made and checked |
| "go back to how it was before this" | the delivery is undone, and history is kept |

After a delivery is saved, Spekko suggests `/clear`. A clean conversation is
faster and makes fewer mistakes, and the work is not lost: the state is in the
project. When you said in the conversation how you like to work, it first offers
to keep that in `CLAUDE.local.md`, which is only yours. Go on with `/spekko:do`.

## Every day

| You want to | Say or run |
|---|---|
| change anything | what you want, or `/spekko:do <what>` |
| know where things stand | "where are we?" or `/spekko:status` |
| understand a part of the code | "how does X work?" or `/spekko:map <part>` |
| understand a change | "explain this branch" |
| have something reviewed again | "review this branch" |
| look for leaked secrets | "check for leaked secrets" |
| work in the other mode | "switch to code mode" |
| bring the project to a new version of Spekko | `/spekko:init upgrade` |

## A project that already has its own method

When the project has workflow rules, a large spec, task lists or its own skills,
`/spekko:init` shows what it found and asks whether Spekko takes over the
workflow. If so, it first reads what is there and tells you what it understood:
what the finished product is meant to be, what works, what is missing, and the
rules that never bend. You correct it before anything is written. Then:

- the rules of the product move to the constitution, word for word;
- the existing spec, code standards and decision log stay where they are and keep
  being used; `spekko-lint` can list the rules of that spec that nothing tests;
- open tasks become a short list of deliveries;
- you get the list of skills, agents and hooks that became redundant, and they
  are removed only if you say so.

## Coming from an earlier version

Projects set up before the single flow keep working. `/spekko:init upgrade`
converts the configuration, turns the open items of the roadmap into the list of
deliveries, and deletes nothing. Finish an open slice first.

| Before | Now |
|---|---|
| `/spekko:shape`, `build`, `adjust`, `close`, `quick`, `commit` | `/spekko:do`, or plain words |
| `/spekko:explain`, `trace`, `sweep`, `spec` | just ask; `spekko-lint` reports rules without tests |
| presets, profiles and control levels | the risk of each request |
| simplified and complete experience, tutorial | the `result` and `code` modes |
| Git autonomy | the mode: `result` merges what you accept, `code` leaves merging to you |
| roadmap and slice files | the list in `spekko/product.md`, and Git |
