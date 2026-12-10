# Pack: security

For anything with users, accounts, payments, personal data or exposure to the
internet. Enable it with `security` under `packs:`.

## Configuration

- `commands.audit` (slow gate): dependency and secret scanners, for example
  `pip-audit`, `npm audit --audit-level=high`, `cargo audit`, `gitleaks detect`.
- `critical_areas`: authentication, authorization and ownership, secrets,
  personal data, payments, anything the constitution names.

## Steps by skill

- **init:** detect authentication and session libraries, payment SDKs,
  personal data fields, public endpoints; propose critical areas, the audit
  commands, and constitution rules such as: secrets only from configuration;
  every query of owned data filters by owner, and another owner's item is
  answered as not found; input from outside is validated at the boundary;
  errors never expose internals.
- **shape:** a slice that touches a critical area gets a "Threats" section of
  three to six lines: who could misuse what, the protection, and the
  acceptance criterion that proves it (for example "AUTH-AC9: Given another
  account's item, when it is requested, then the answer is not found"). Abuse
  cases become acceptance criteria, not prose.
- **build:** tests first for critical areas (every profile, not only standard
  and strict); validation at the boundary; no secret in code, tests, logs or
  messages.
- **prove:** `commands.audit` in the slow gate. A high or critical finding
  fails the gate: upgrade, replace, or ask the maintainer to accept it with a
  reason recorded in `spekko/decisions.md` and an expiry date.
- **review:** the checklist below, on every slice diff.
- **close:** `/spekko:sweep` on every slice that touched a critical area,
  whatever the profile.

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
  code or fixtures; personal data collected only as the spec says.
- Abuse: rate limits or lockouts where the spec asks for them; uploads checked
  by content and size.
- Dependencies: new ones pinned and audited.
