---
name: sweep
description: Security sweep for secret leakage, protected data and the constitution's critical areas - tracked files, code, history, configuration and outgoing connections. Read-only. Use before publishing, after work in a critical area, or when the maintainer asks.
allowed-tools: Read, Grep, Glob, Bash(git status*), Bash(git log*), Bash(git ls-files*), Bash(git grep*)
---

Check that secrets and protected data cannot leak, and that the critical areas
of `spekko/constitution.md` hold. Read-only. Never print a secret value: show
only the file, the line and the kind of finding.

1. **Tracked files.** No file under `protected_paths` is tracked
   (`git ls-files`), and `.gitignore` covers them.
2. **Secrets in code.** Search code, fixtures, docs and examples for text that
   looks like keys, tokens, passwords or private keys. Example files hold only
   obvious placeholders.
3. **Secret paths.** Follow each secret from where it is read to where it is
   used: settings, logs, exceptions, responses, error messages, URLs, client
   code and storage. It must reach only its destination.
4. **Critical areas.** For each one in the constitution, check its "always
   prove" rules against the code and the tests (for example ownership filters
   on every query of owned data).
5. **Configuration.** Debug off by default; secrets only from the environment
   or the configured store; network exposure as the constitution says.
6. **Outgoing connections.** List the external destinations the code
   contacts; each must be one the constitution allows.
7. **History.** Search the Git history for key-like text and for protected
   files ever committed.
8. Report by severity, in the conversation language: file and line, why it
   matters, the fix. If all is clean, say what was checked and what could not
   be.

When `tutorial: true` is set in `spekko/config.local.yaml` or
`spekko/config.yaml`, also follow `${CLAUDE_PLUGIN_ROOT}/reference/tutorial.md`.
With `experience.version: simplified`, follow
`${CLAUDE_PLUGIN_ROOT}/reference/experience.md`.
