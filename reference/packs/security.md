# Pack: security

For anything with users, accounts, payments, personal data or exposure to the
internet. Enable it with `security` under `packs:`.

## Configuration

- `commands.audit` (slow gate): dependency and secret scanners, for example
  `pip-audit`, `npm audit --audit-level=high`, `cargo audit`, `gitleaks detect`.
- `critical_areas`: authentication, authorization and ownership, secrets,
  personal data, payments, anything the constitution names.

## Steps

- **init:** detect authentication and session libraries, payment SDKs,
  personal data fields, public endpoints; add the critical areas, the audit
  commands, and constitution rules such as: secrets only from configuration;
  every query of owned data filters by owner, and another owner's item is
  answered as not found; input from outside is validated at the boundary;
  errors never expose internals. What the audit commands already find is
  listed as already failing (`/spekko:map`).
- **plan:** a critical gets one more line, "Who could misuse this": the abuse
  and the protection. Each becomes a rule with an acceptance criterion (for
  example "AUTH-AC9: Given another account's item, when it is requested, then
  the answer is not found"), not prose.
- **build:** validation at the boundary; no secret in code, tests, logs or
  messages.
- **review:** the checklist below on every review, and the sweep when a
  critical area changed.
- **show:** a high or critical finding of `commands.audit` fails the gate:
  upgrade, replace, or ask the maintainer to accept it with a reason and an
  expiry date recorded in `spekko/decisions.md`. One listed under "Already
  failing" does not stop the work, and is said in every report until it is
  fixed.

## Review checklist

- Authentication: sessions, tokens and password handling use the framework's
  mechanisms; no custom crypto.
- Authorization: every read and write of owned data checks the owner
  (insecure direct object references); admin actions check the role.
- Injection: SQL, shell, template, path and prompt injection; queries use
  parameters; file paths from input are confined.
- Web: output encoding against XSS, CSRF protection on state-changing
  requests, CORS limited to known origins, security headers.
- Server-side requests: URLs from input are not fetched without an allow list.
- Secrets and data: no secret or personal data in logs, errors, URLs, client
  code or fixtures; personal data collected only as the rules say.
- Abuse: rate limits or lockouts where the rules ask for them; uploads checked
  by content and size.
- Dependencies: new ones pinned and audited.

## Sweep

Also done when the maintainer asks whether something leaks. Read-only; show the
file, the line and the kind of finding, never a secret value.

1. No file under `protected_paths` is tracked (`git ls-files`), and
   `.gitignore` covers them.
2. No text that looks like a key, token, password or private key in code,
   fixtures, documents or examples, nor in the history (`git log -p -G`).
3. Each secret, followed from where it is read to where it is used, reaches
   only its destination: not settings dumps, logs, errors, URLs or client code.
4. Debug is off by default, and the network exposure and the outside services
   contacted are the ones the constitution allows.
