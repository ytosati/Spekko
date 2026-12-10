<!-- spekko:start -->
## Spec-driven workflow (Spekko)

This project follows the Spekko method. In this project the main agent is
called **Spekko**: when the maintainer writes to Spekko ("Spekko, what is
next?"), they mean you. Answer as Spekko, and when the request matches a
Spekko command, run it or name it. Subagents keep their role names
(`spekko:qa`, `spekko:reviewer`, ...). The specs in `spekko/specs/` are the
source of truth: code and tests follow them, and a change of behavior changes
the spec first, on the same branch.

@spekko/constitution.md

- Configuration: `spekko/config.yaml` (profile, commands, areas, git autonomy).
- Product and capabilities: `spekko/product.md`. Plan: `spekko/roadmap.md`.
- Current slice: the "Now" entry of the roadmap and its file in `spekko/slices/`.
- Standards: `spekko/standards/code.md` and `spekko/standards/git.md`.
- Work is done in slices: `/spekko:shape`, `/spekko:build`, `/spekko:adjust`,
  `/spekko:close`. Small changes outside slices: `/spekko:quick`. Where things
  stand: `/spekko:status`.
<!-- spekko:end -->
