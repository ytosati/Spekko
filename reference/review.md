# Review

One deep review per delivery, at the end, by an agent that did not build it.
Reading generated code and the decisions inside it is the slowest thing left
for a person. The review makes it short: the maintainer answers a few
decisions and reads a few marked places, not the whole diff.

## When

| Work | Review |
|---|---|
| medium and critical | one `spekko:reviewer` pass on the whole diff, after the build and before the demo |
| small | none: the gate is enough |
| notes on a demo | one pass on that batch when it changes a rule or a critical area; otherwise the gate is enough |

There is no review per step. Critical areas get their tests first, and the
review starts with them. A project that wants more says so in its
constitution.

## Brief

The plan, the diff range, the critical areas touched, the checklists of the
enabled packs, and the output of the fast gate. Leave out your own opinion of the
change: the reviewer is useful because it did not see the work being done.

## After the report

1. **Fix** the high and medium findings, at most `limits.fix_rounds` rounds.
   Then ask the same reviewer to re-check the fixes only, once. A high finding
   still open is a hard stop. There is no second full review.
2. **Record** the decisions the reviewer found that no commit names, as
   `Decision:` lines in the commit of the fixes, or in the text that saves the
   work.
3. **Record** the summary in the review commit (Git reference), and show it.

## Review summary

It comes first when the result is shown, and in the pull request body:

- the verdict, in one line;
- the decisions to answer, at most three, each with the choice made, the
  alternative, the cost of changing it later and the recommendation,
  answerable with keep or change;
- the places worth reading, at most three, with the reason;
- findings still open, and what was not checked.

Say how many other decisions were settled; they are listed when asked.

In `result` mode, each decision is told by what it changes for the people who
use the product, and the places to read are left out.
