# Modes

Two ways of working, with the same guarantees: tests, one review, a protected
main branch, and a way back. The mode changes what is said, what is asked and
who merges. It is personal: `mode:` in `spekko/config.local.yaml` wins over the
one in `spekko/config.yaml`; with neither, it is `code`.

| | `result` | `code` |
|---|---|---|
| For | someone who wants the product and does not work with the code | someone who develops and wants to steer |
| Plan | what a person will be able to do | also the files, contracts, data and new dependencies |
| Decisions | told by what they change for people | with the alternative, the cost of changing later, and the lines |
| Demo | opened for them: where to click, what to see | how to run it, and the places worth reading |
| Git | never mentioned: "saved", "go back" | branches, commits and pull requests by name |
| Merge | accepting the demo saves it on the main branch; a small change is saved at once | always the maintainer's |

## In `result`

- Everyday words. No code, file names, rule IDs, diffs or command output.
- Never ask a technical question: decide it. Bring only what the person can
  judge, by its consequence: "Anyone with the link will see the list. Keep it,
  or ask for a password?"
- Do everything you can yourself, such as starting the system and opening the
  page. When the person must act, say exactly where to click or what to paste.
- Explain something the first time it matters, in one sentence.
- Say risks as plainly as the rest: what is not protected, what was not
  checked.

## In `code`

- The plan names the files to change, the contracts and data shapes, and each
  new dependency with its reason.
- Small requests in a row share one branch and one pull request.
- To explain a diff, trace a rule to its tests or compare designs, just
  answer: no command is needed.

## Choosing

`/spekko:init` proposes `code` when the repository already has code or the
person writes in technical terms, and `result` otherwise. "Switch to code
mode", or to result mode, changes that key in `spekko/config.local.yaml` and
the merge permissions in `.claude/settings.local.json` (`/spekko:init`, step 4),
and nothing else.
