# Experience: complete or simplified

How Spekko works with each person. It is personal: set it in
`spekko/config.local.yaml`, so in a team each person picks their own.
`/spekko:init` asks it first.

```yaml
experience:
  version: simplified       # complete | simplified
  keep: [git]               # with simplified: git, code, advanced
```

The method is the same in both versions: plans, gates, tests, specs and what
goes into the repository are identical. Only what is asked and how it is said
change.

## Choosing a version

| Version | In plain words | Choose it when |
|---|---|---|
| `complete` (default) | Every option explained and asked at setup, and the full detail while working: code, file names, rule IDs, Git, test output. | you want to follow and steer every part |
| `simplified` | A setup of one or two questions, and a conversation about what the product does, not how the code does it. Spekko still plans, tests, shows a demo and keeps every version safe in Git; it just does not make you deal with the details. | you want to focus on the result, or software projects are new to you |

## What simplified changes

While working:

- everyday words; a rule named by what it says, with its ID in parentheses;
- no code, file names or diffs in replies;
- Git done quietly: the work is saved as it goes and kept apart until the
  maintainer keeps it, without Git terms;
- every command the maintainer must run given whole, ready to copy, with
  where to run it;
- demo steps as things a person does on screen;
- when the next step is the maintainer's (approving a plan, trying a demo,
  keeping the result by merging it), exactly what to click or type.

At setup (`/spekko:init`):

- ask only the version and what to keep, the tutorial, the pilot when the
  preset is `personal` (control: "Pilot") and, for a new project, the goal;
- take the recommended preset, the detected packs and critical areas, and
  the defaults, without asking; list them in the summary, one line each;
- still ask the preset when detection points to `commercial`: a project with
  real users' data deserves a choice.

## Keeping parts in full

`keep` brings parts of the complete version back, one by one:

| Item | Keeps |
|---|---|
| `git` | branches, commits and pull requests by name, each explained the first time |
| `code` | code, file names and diffs in replies |
| `advanced` | at setup, the questions on preset, critical areas, packs, CI and control level; while working, the advanced commands when they fit (`/spekko:trace`, `/spekko:sweep`, `--guided`, `--auto`, `--pilot`) |

To change later, edit the keys, or ask any skill to switch: it edits only
these keys.
