---
name: do
description: Do a piece of work in a project that has spekko/config.yaml - build something new, change or fix something, adjust what was just shown, undo a change, continue unfinished work, or take the next delivery. Sizes the request by risk, agrees on a short plan when it matters, builds with tests, has the code and the decisions reviewed once, shows the result running and saves it. Use for every request to change the product, typed or in plain words.
argument-hint: "[what you want, in your own words; empty: the next delivery] [--direct]"
---

Do this: $ARGUMENTS

Read first, all short: `${CLAUDE_PLUGIN_ROOT}/reference/operating-rules.md`,
`${CLAUDE_PLUGIN_ROOT}/reference/modes.md` (how to speak, what to show, who
merges) and `${CLAUDE_PLUGIN_ROOT}/reference/git.md`.

## 1. Find where things stand

- Look at `git status`, the current branch and the unfinished branches (Git
  reference). Changes in the tree that are not yours: stop and ask.
- **An answer to what you asked or showed** goes to its step: an approved plan
  to step 4, notes or an acceptance to steps 6 and 7.
- **An empty request** continues the unfinished branch; with none, it takes the
  first open delivery of `spekko/product.md` that has no pull request waiting.
  When it depends on one that is waiting, say so and ask for that merge.
- **Another subject while a branch is unfinished:** a small one is done on its
  own branch, or on the open one for small requests (`code` mode), and then you
  come back. Otherwise ask, in one line, whether to finish first or set the
  branch aside (Git reference).
- **To resume,** read the plan and the decisions with `git log <main>..HEAD`. A
  branch of the earlier flow has its plan in `spekko/slices/`. The last review
  commit says what was reviewed and shown: when code changed after it, or there
  is none, review and show before saving, even if the maintainer says it is
  good.

## 2. Size it by risk

| Size | When | Path |
|---|---|---|
| **small** | easy to undo, in one place, nothing to agree on first: a fix, a text, a style, an option | build, gate, save |
| **medium** | new behavior, or a change in several places | plan, build, review, show, save |
| **critical** | changes who can access what, secrets, money, personal data, how stored data is kept, a contract others use, a critical area of the config, or something that cannot be undone | medium, with the rules in a spec and the tests before the code |

- Say the size and the reason in one line, and go on. The maintainer may raise
  it, or lower a medium to small. A critical is never lowered.
- Judge by what a mistake would cost, not by the number of lines. Showing data
  in another way is not changing it. In a new project, storing data for the
  first time is medium unless it is personal.
- Work that proves larger or riskier than its size stops and moves up.
- More than one thing to show means more than one delivery: list them in
  `spekko/product.md`, in order, and do the first.

**Small** must not feel slower than the same request without Spekko: no plan,
no question, no extra file, no review agent. Create the branch, make the
change, with a test that fails before it when it is a fix or a behavior, run
the tests of what changed (operating rules, "The gates"), and read the diff once
before saving (step 7): when it touches a critical area, how data is stored,
permissions, CI, or a dependency beyond a compatible update, it was not small,
so move it up. Report in two lines: what changed, and the size with its reason.

## 3. Plan (medium and critical)

In the conversation, at most 15 lines, no file:

- **Result:** what a person can do when it is ready.
- **How we will see it:** the steps of the demo.
- **Left out:** what someone could expect and is not included.
- **Questions:** at most three, each with your recommendation first. Settle
  everything else yourself.
- **Rules** (critical): each in one sentence, with an example that breaks it.
- **Going back** (when stored data changes): how to undo it without losing what
  is written after.
- What the mode and the enabled packs add.

The first delivery of a new project is the thinnest version that runs end to
end, with the gate commands working.

Ask the questions and the approval in one round (operating rules, "How to ask"),
and wait for the yes. When the request says to go straight ahead (`--direct`,
"just do it"), show the plan of a medium and go on. A critical always waits.

## 4. Build

1. Create the work branch. Its first commit carries the plan (git reference);
   in a critical, that commit writes the rules in the spec
   (`${CLAUDE_PLUGIN_ROOT}/reference/formats.md`) and, for a new area, adds it to
   `critical_areas` in the config and to the constitution.
2. **Protect what works.** In existing code, when no test covers the behavior
   the change could break, first write tests that pin it as it is today, for
   the part you will change only.
3. Critical: `spekko:qa` writes the failing tests of the rules before the code.
   They are committed with the code that makes them pass.
4. Build in steps that leave the project working: the code with its tests, the
   fast gate, a commit. Do it yourself; use one agent per area, in parallel,
   only when two or more areas have real work (operating rules).
5. Write a decision the maintainer would want to know in the body of the
   commit that makes it: `Decision: <choice>, instead of <alternative>`.
6. Past `limits.max_changed_lines` (git reference), stop at a point that works,
   show that, and list the rest as the next delivery.

## 5. Review

One pass over the code and the decisions, by an agent that did not build it.
Follow `${CLAUDE_PLUGIN_ROOT}/reference/review.md`.

## 6. Show

1. Run the slow gate (operating rules, "The gates").
2. Start the system with `commands.run` and walk every step yourself, by
   `demo.kind`: `ui` in the browser pane, at each width of `demo.viewports`,
   with screenshots; `api` and `service` by calling the endpoints; `cli` and
   `library` by running the commands; `model` as the ai pack says. Then run
   `demo.extra_checks`. Fix what is broken before showing, and run again the part
   of the gate it touches.
3. Record the review commit (Git reference), so that another session knows this
   was reviewed and shown.
4. Hand over, in this order: the review summary, how to open it, the steps with
   what to see in each, what was left out, and how it was done (modes, "At the
   end of a piece of work").
5. Ask the decisions of the review and the acceptance in one round (operating
   rules, "How to ask"), and wait for the yes. Apply notes as one batch on the
   same branch, run the fast gate, walk the steps they touch and show those
   again. A new idea becomes a delivery in `spekko/product.md`. After
   `limits.adjust_rounds` batches, offer to save what works and go on in the next
   delivery.

## 7. Save

1. Bring the main branch in when it moved (Git reference). Set the specs this
   work built to `active`. The fast gate passes on the last commit, the whole
   suite passed on this code or is left to the CI (operating rules, "The
   gates"), and `spekko-lint`, when the project has specs, reports no error and
   no rule of this work without a test.
2. Keep only what will matter later: a decision that is costly to change, in
   `spekko/decisions.md`; a rule that changed while building, in its spec; the
   delivery ticked in `spekko/product.md` (added, when it was not on the list),
   and the ones after it revised with what was learned. Take out of "Already
   failing" what this work fixed.
3. Save as the mode says (git reference): `result` merges, `code` opens the
   pull request.
4. Report what is possible now, how to undo it, and the next delivery in one
   line. Then suggest the fresh start (modes).

## Undo

When the maintainer wants to go back, say in one line what will be undone and
what will not, then follow "Undo" in the git reference, data included. History
is never rewritten.
