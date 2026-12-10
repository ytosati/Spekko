# Changelog

All notable changes to Spekko. The format follows Keep a Changelog and the
version follows Semantic Versioning.

## [0.1.0] - 2026-12-10

### Added

- The slice loop: `/spekko:shape`, `/spekko:build`, `/spekko:adjust`,
  `/spekko:close`, with two human gates (shape and demo).
- Project setup and brownfield mapping: `/spekko:init`, `/spekko:map`.
- Fast lane and supporting skills: `/spekko:quick`, `/spekko:spec`,
  `/spekko:status`, `/spekko:trace`, `/spekko:explain`, `/spekko:sweep`,
  `/spekko:commit`.
- Agents: `implementer`, `qa`, `reviewer`, `spec-reviewer`, `architect`,
  `mapper`, `docs-writer`.
- Three independent settings: profile (`lite`, `standard`, `strict`), control
  level (`guided`, `recommended`, `auto`, also per run by flag) and Git
  autonomy (`push`, `commit`, `ask`).
- Guard hook: blocks the main branch, force-pushes, destructive commands and
  protected paths; tested on Linux, macOS and Windows.
- Templates for the project files, and the method and guides in English and
  Portuguese.
