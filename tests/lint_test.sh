#!/usr/bin/env bash
# Tests of bin/spekko-lint.sh: a valid project passes, and each case breaks one
# rule and expects its message. Run: bash tests/lint_test.sh

lint="$(cd "$(dirname "$0")/.." && pwd)/bin/spekko-lint.sh"
work=$(mktemp -d)
trap 'rm -rf "$work"' EXIT

# A small valid project: two capabilities, a slice, a test and an evaluation.
make_template() {
  mkdir -p "$work/template/spekko/specs" "$work/template/spekko/slices" "$work/template/tests" "$work/template/evals"
  cd "$work/template" || exit 1
  git init -q
  cat > spekko/config.yaml <<'EOF'
packs:
  - ai
tracked:
  datasets:
    - id: harvest-2025-val
      path: data/eval/harvest.parquet
      version: "sha256:abc"
  prompts: []
limits:
  spec_max_lines: 300
EOF
  cat > spekko/specs/auth.md <<'EOF'
# Accounts

Prefix: AUTH · Status: active · Owner area: backend

## Rules
- AUTH-R1: An account is locked after five failed sign-ins.
- AUTH-R2: Removed.

## Acceptance criteria
- AUTH-AC1 (AUTH-R1): Given four failures, when the fifth fails, then the account is locked.
EOF
  cat > spekko/specs/irrigation.md <<'EOF'
# Irrigation advice

Prefix: IRRIG · Status: draft · Owner area: model

## Rules
- IRRIG-R1: Advice flags fields that need water. See AUTH-R1 for access.

## Acceptance criteria
- IRRIG-AC1 (IRRIG-R1): metric recall >= 0.85 on eval "harvest-2025-val"
EOF
  cat > spekko/slices/s1-lockout.md <<'EOF'
# S1: Lockout

Status: building · Branch: slice/s1-lockout · Capabilities: AUTH · Milestone: M1

## Tasks
- [ ] S1-T1: lock accounts — Covers: AUTH-AC1 — Done when: the test passes
EOF
  printf 'def test_auth_ac1_locks():  # AUTH-AC1\n    pass\n# UTF-R8 and HTTP-R200 are not spec IDs\n' > tests/test_auth.py
  printf 'SUITE = "IRRIG-AC1 recall"\n' > evals/irrigation.py
  cat > spekko/roadmap.md <<'EOF'
# Roadmap

## Milestones
- M1 Safe accounts — active — exit: a locked account stays locked
  Route (provisional; tasks come from /spekko:shape):
  - [ ] S1 Lockout — an account locks after failed logins — building
  - [ ] S2 Unlock — a locked account is unlocked by email — `/spekko:shape unlock`
- M2 Advice — planned

## Now
- S1 Lockout (M1) — building
EOF
}

make_template

# Each case works on its own copy of the project, so the checks run in batches
# of 8 in the background, since starting processes is slow on Windows, and
# print in order at the end.
projects=0
make_project() {
  projects=$((projects + 1))
  project="$work/p$projects"
  cp -R "$work/template" "$project"
  cd "$project" || exit 1
}

cases=0
expect() {
  cases=$((cases + 1))
  run_case "$project" "$@" > "$work/result-$(printf '%03d' "$cases")" &
  if ((cases % 8 == 0)); then wait; fi
}
run_case() {
  local project=$1 name=$2 code=$3 message=$4 output status
  output=$(bash "$lint" "$project" 2>&1)
  status=$?
  if [[ $status -ne $code ]]; then
    printf 'FAIL  %s (exit %s, expected %s)\n%s\n' "$name" "$status" "$code" "$output"
  elif [[ -n $message && $output != *"$message"* ]]; then
    printf 'FAIL  %s (missing "%s")\n%s\n' "$name" "$message" "$output"
  else
    printf 'ok    %s\n' "$name"
  fi
}

make_project
expect "a valid project passes" 0 "0 error(s), 0 warning(s)"

make_project
printf -- '- AUTH-R1: Duplicate.\n' >> spekko/specs/auth.md
expect "duplicate ID" 1 "AUTH-R1 is already defined at spekko/specs/auth.md:6"

make_project
printf -- '- IRRIG-R2: Wrong prefix in the auth file? no: AUTH file gets IRRIG.\n' >> spekko/specs/auth.md
expect "ID with another file's prefix" 1 "IRRIG-R2 does not use the file prefix AUTH"

make_project
printf '# AUTH-R9\n' >> tests/test_auth.py
expect "citation of an undefined ID" 1 "tests/test_auth.py:4: AUTH-R9 is not defined"

make_project
printf -- '- AUTH-AC2 (AUTH-R7): Given x, when y, then z.\n' >> spekko/specs/auth.md
expect "criterion citing an undefined rule" 1 "AUTH-R7 is not defined"

make_project
printf '# AUTH-R2\n' >> tests/test_auth.py
expect "citation of a removed ID is a warning" 0 "AUTH-R2 was removed"

make_project
printf -- '- IRRIG-AC2 (IRRIG-R1): metric recall above 0.8 on the validation set\n' >> spekko/specs/irrigation.md
expect "malformed metric criterion" 1 "a metric criterion reads"

make_project
printf -- '- IRRIG-AC2 (IRRIG-R1): metric precision >= 0.9 on eval "unknown-set"\n' >> spekko/specs/irrigation.md
expect "metric on an undeclared evaluation set" 1 "\"unknown-set\" is not declared"

make_project
printf '\n[DECIDE] Which lockout duration?\n' >> spekko/slices/s1-lockout.md
expect "open decision in a slice being built" 1 "open [DECIDE] in a slice whose status is building"

make_project
sed -i.bak 's/Status: building/Status: shaping/' spekko/slices/s1-lockout.md && rm spekko/slices/s1-lockout.md.bak
printf '\n[DECIDE] Which lockout duration?\n' >> spekko/slices/s1-lockout.md
expect "open decision while shaping is fine" 0 ""

make_project
printf '# Other\n\nPrefix: AUTH · Status: draft\n' > spekko/specs/other.md
expect "prefix shared by two capabilities" 1 "prefix AUTH is also used"

make_project
mkdir -p spekko/specs/billing
printf 'Prefix: BILL\n- BILL-R1: a\n' > spekko/specs/billing/invoices.md
printf 'Prefix: BILL\n- BILL-R2: b\n' > spekko/specs/billing/refunds.md
expect "one prefix across a capability folder" 0 ""

make_project
for i in $(seq 1 310); do printf 'line\n' >> spekko/specs/auth.md; done
expect "spec over the size limit is a warning" 0 "over limits.spec_max_lines"

make_project
sed -i.bak 's/Milestone: M1/Milestone: M3/' spekko/slices/s1-lockout.md && rm spekko/slices/s1-lockout.md.bak
expect "slice naming a milestone the roadmap lacks" 1 "milestone M3 is not listed"

make_project
sed -i.bak 's/ · Milestone: M1//' spekko/slices/s1-lockout.md && rm spekko/slices/s1-lockout.md.bak
expect "slice without a milestone passes" 0 "0 error(s), 0 warning(s)"

make_project
printf -- '- AUTH-AC2 (AUTH-R1): Given x, when y, then z.\n' >> spekko/specs/auth.md
expect "active criterion with no test is a warning" 0 "AUTH-AC2: no test or evaluation cites it"

make_project
printf -- '- AUTH-AC2 (AUTH-R1): Given x, when y, then z.\n' >> spekko/specs/auth.md
printf 'def test_auth_ac2_unlocks():\n    pass\n' >> tests/test_auth.py
expect "ID in a test name counts" 0 "0 error(s), 0 warning(s)"

make_project
printf -- '- AUTH-AC2 (AUTH-R1): Given x, when y, then z.\n' >> spekko/specs/auth.md
printf 'About AUTH-AC2.\n' > notes.md
expect "ID in a document is not a test" 0 "AUTH-AC2: no test or evaluation cites it"

make_project
printf -- '- AUTH-R3: A rule nobody checks.\n' >> spekko/specs/auth.md
expect "active rule with no criterion is a warning" 0 "AUTH-R3: no criterion, test or evaluation cites it"

make_project
printf -- '- IRRIG-R2: Not built yet.\n' >> spekko/specs/irrigation.md
expect "rule of a draft spec needs no test yet" 0 "0 error(s), 0 warning(s)"

make_project
mkdir -p "$work/old" && mv spekko/slices spekko/roadmap.md "$work/old/"
expect "project without slices or roadmap" 0 "0 error(s), 0 warning(s)"

# A spec from before Spekko, with the lines given added to it
old_spec() {
  mkdir -p docs
  printf 'existing_spec:   # before Spekko\n  files:\n    - docs/spec.txt   # the rules\n  manual_checks: [docs/checks.md]\n' >> spekko/config.yaml
  printf '%s\n' '- RN-01: Has a test.' '- RN-02: Has a criterion.' '- **RN-03**: Only the code names it.' \
    '- RN-04: Removed.' '- RN-05: Checked by hand.' '- CA-01 (RN-02): Given x, then y.' "$@" > docs/spec.txt
  printf '### RN-05: by hand\n' > docs/checks.md
  printf '# RN-01, HTTP-404\ndef test_t9_ca01_y():\n    pass\n' > tests/test_old.py
  printf '# RN-03 lives here\n' > app.py
}
make_project
old_spec
expect "a rule of an earlier spec that only the code names" 0 "docs/spec.txt: 1 of 5 rules and criteria have no test or manual check: RN-03"

make_project
old_spec '- CA-02 (RN-02,' '  RN-03): See RN-01.'
expect "a criterion of an earlier spec that nothing checks" 0 "docs/spec.txt: 1 of 6 rules and criteria have no test or manual check: CA-02"

make_project
old_spec '- RN-06 (replaces RN-03): Has a test.' '- RN-07: See also (RN-03): has a test.'
printf '# RN-06 RN-07\n' >> tests/test_old.py
expect "naming a rule is not checking it" 0 "docs/spec.txt: 1 of 7 rules and criteria have no test or manual check: RN-03"

make_project
old_spec
printf '# RN-03\n' >> tests/test_old.py
expect "an earlier spec with every rule checked" 0 "0 error(s), 0 warning(s)"

make_project
printf 'existing_spec:\n  files: [docs/rules.md, "docs/the criteria.md"]\n' >> spekko/config.yaml
mkdir -p docs
printf -- '- RN-01: a\n- RN-02: b\n' > docs/rules.md
printf -- '- CA-01 (RN-01): a\n' > "docs/the criteria.md"
printf '# CA-01\n' > tests/test_old.py
expect "an earlier spec in two files" 0 "docs/rules.md: 1 of 2 rules and criteria have no test or manual check: RN-02
spekko-lint: 0 error(s), 1 warning(s)"

make_project
printf 'existing_spec:\n  files:\n    - docs/none.md\n  manual_checks: []\n' >> spekko/config.yaml
expect "an earlier spec that does not exist" 1 "docs/none.md is not a file"

make_project
printf 'existing_spec:\n  - docs/spec.md\n' >> spekko/config.yaml
expect "an earlier spec outside files" 1 "docs/spec.md goes under files: or manual_checks:"

make_project
printf 'existing_spec:\n  files: []                 # rules\n  manual_checks: []\n' >> spekko/config.yaml
expect "no earlier spec" 0 "0 error(s), 0 warning(s)"

project="$work/missing"
expect "not a Spekko project" 2 "cannot open"

wait
cat "$work"/result-*
passed=$(cat "$work"/result-* | grep -c '^ok')
failures=$((cases - passed))
if [[ $failures -gt 0 ]]; then
  printf '\n%d failing case(s)\n' "$failures"
  exit 1
fi
printf '\nall cases pass\n'
