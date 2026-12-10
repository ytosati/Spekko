#!/usr/bin/env bash
# Tests of bin/spekko-lint.sh: a valid project passes, and each case breaks one
# rule and expects its message. Run: bash tests/lint_test.sh

lint="$(cd "$(dirname "$0")/.." && pwd)/bin/spekko-lint.sh"
work=$(mktemp -d)
trap 'rm -rf "$work"' EXIT
failures=0

# A small valid project: two capabilities, a slice, a test and an evaluation.
make_project() {
  rm -rf "$work/p"
  mkdir -p "$work/p/spekko/specs" "$work/p/spekko/slices" "$work/p/tests" "$work/p/evals"
  cd "$work/p" || exit 1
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

expect() {
  local name=$1 code=$2 message=$3 output status
  output=$(bash "$lint" "$work/p" 2>&1)
  status=$?
  if [[ $status -ne $code ]]; then
    printf 'FAIL  %s (exit %s, expected %s)\n%s\n' "$name" "$status" "$code" "$output"
    failures=$((failures + 1))
  elif [[ -n $message && $output != *"$message"* ]]; then
    printf 'FAIL  %s (missing "%s")\n%s\n' "$name" "$message" "$output"
    failures=$((failures + 1))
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
printf '\n[DECIDE:business] How are accented names ordered?\n' >> spekko/slices/s1-lockout.md
expect "open typed decision in a slice being built" 1 "open [DECIDE] in a slice whose status is building"

make_project
printf '\n- [ASSUMED:technical] SQLite for storage\n' >> spekko/slices/s1-lockout.md
expect "typed assumption in a slice being built passes" 0 "0 error(s), 0 warning(s)"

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
sed -i.bak 's/^## Milestones$/## Marcos/' spekko/roadmap.md && rm spekko/roadmap.md.bak
expect "translated Milestones heading is named once" 1 "there is no \"## Milestones\" heading"

expect_outside() {
  bash "$lint" "$work/missing" > /dev/null 2>&1
  if [[ $? -eq 2 ]]; then printf 'ok    not a Spekko project\n'; else printf 'FAIL  not a Spekko project\n'; failures=$((failures + 1)); fi
}
expect_outside

if [[ $failures -gt 0 ]]; then
  printf '\n%d failing case(s)\n' "$failures"
  exit 1
fi
printf '\nall cases pass\n'
