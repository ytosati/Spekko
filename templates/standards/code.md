# Code standards

Applies to every new or changed line, written by a person or an agent.

## Comments

Code is read by people. A comment is the last resort, not the documentation.

| Where | What to write | Size |
|---|---|---|
| Top of a file | what the module is, and the document that details it when there is one | 1-3 lines |
| Function, class, component | a label for what it is; parameters only when not obvious | 1-2 lines |
| Inside the code | only the non-obvious why, especially why a line is NOT the simplest one | 1-2 lines |

Never in a comment:

- what a line does or how (the code says it);
- history: dates, "used to be", "fixed in", version numbers;
- people's names or incidents told at length;
- business rules explained: the tests show them, and the rules of a critical
  area live in `spekko/specs/`; the comment points there (`see AUTH-R3`);
- commented-out code: delete it, Git remembers.

| Content that left the code | Where it goes |
|---|---|
| Behavior | its tests |
| Rules of a critical area | `spekko/specs/` |
| Why a protection or convention exists | `spekko/decisions.md` |
| What changed and when | the commit message |

## Structure

- High cohesion, low coupling: each module does one thing.
- Business rules live in one layer (services, use cases, domain), never in
  views, controllers, serializers or components.
- Validation is pure: no network, no writes.
- Differences between external providers stay inside one adapter each; only a
  factory chooses the adapter.
- Secrets are read from configuration in one place, and never stored, logged or
  returned.
- In a critical area, a change of behavior changes the rule first, then its
  test, then the code, on the same branch.

## Tests

- Test what is costly to get wrong: business rules, critical areas, parsing of
  external input, and the main path of each delivery's demo. Do not enumerate
  every visual state or rare combination.
- When the project has end-to-end tests, one per delivery covers its demo's
  main path; earlier ones keep passing.
- A test that protects a rule cites its ID in its name or docstring.
- Tests never use the network, real credentials or real personal data.
- An edge case gets a test when it comes from a rule, a security concern or a
  real bug.

## Writing for a shared repository

- Everything committed describes the project only: no first person, no
  personal context, no references to conversations or to how the work was
  organized.
- Tone: professional, neutral and friendly.
- Personal preferences live outside the repository (`CLAUDE.local.md`,
  `spekko/config.local.yaml`).
