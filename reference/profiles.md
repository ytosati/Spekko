# Profiles

The profile is set in `spekko/config.yaml` (`profile:`). Every skill reads it
and applies the column below. A project may override a single line in its
constitution ("Profile overrides").

The profile decides how much process and verification a slice gets. How often
the maintainer is asked is a separate setting, the control level
([`control.md`](control.md)); any profile works with any control level.

| Aspect | lite | standard | strict |
|---|---|---|---|
| Architecture check at Shape | no | only when the slice makes an expensive decision | every slice that touches a critical area or makes an expensive decision |
| Capability specs | optional; acceptance criteria may live in the slice file | required for every capability a slice changes | required; every rule has at least one acceptance criterion |
| Spec review at Shape | no | when the spec delta adds or changes more than three rules | always |
| Tests written first (`qa`) | never | critical areas | critical areas, and characterization tests before changing legacy behavior anywhere |
| Review during Build | none | per task in a critical area | per task in a critical area |
| Review at the end of Build | self-review against the checklist | one `reviewer` pass on the slice diff | one `reviewer` pass on the slice diff, on the strongest model |
| Traceability at Close | no | reported, does not block | blocks the close when a delivered rule has no test or manual check |
| Security sweep at Close | no | when the slice touched a critical area | always |
| Branch and pull request | slice branch; the PR is optional | slice branch and a PR | slice branch, a PR and CI required before merge |
| Commit granularity | one commit per lane is fine | one commit per task | one commit per task |

Limits (`limits:` in the config) apply to every profile: fix rounds per failing
gate, adjustment rounds after the demo, tasks per slice, and lines per
capability spec.

## Choosing a profile

| Profile | In plain words | Choose it when |
|---|---|---|
| `lite` | The least process: a self-review instead of a review agent, no spec review and no architecture step. | prototypes, study projects, spikes |
| `standard` | Checks where the risk is: tests first and their own review in critical areas, one review of every slice. | most products |
| `strict` | Every safeguard: a spec review on every slice, a rule with no test blocks the close, a security sweep on every slice, CI before merge. | payments, health, regulated or security-sensitive software |
