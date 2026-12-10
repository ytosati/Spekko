#!/usr/bin/env bash
# Tests of hooks/guard.sh: each case feeds a tool-call payload and checks
# whether the guard blocks it. Run: bash tests/guard_test.sh

guard="$(cd "$(dirname "$0")/.." && pwd)/hooks/guard.sh"
work=$(mktemp -d)
trap 'rm -rf "$work"' EXIT
project="$work/project"
mkdir -p "$project/spekko"
git -C "$project" init -q -b main
git -C "$project" -c user.name=test -c user.email=test@example.com commit -q --allow-empty -m init

cat > "$project/spekko/config.yaml" <<'EOF'
protected_paths:
  - .env
  - .env.local
  - data/
  - "secrets/**"   # private keys
  - data/raw/
commands:
  test:
    - pytest -q
  eval:
    - run: "python -m evals.run --data data/raw/harvest.parquet"
      paid: false
    - run: python evals/rag.py --set data/raw/faq.jsonl   # paid provider
      paid: true
git:
  main_branch: main
EOF

failures=0
expect() {
  local expected=$1 name=$2 json=$3 dir=${4:-$project} actual
  printf '%s' "$json" | CLAUDE_PROJECT_DIR="$dir" bash "$guard" 2>/dev/null
  if [ $? -eq 2 ]; then actual=block; else actual=allow; fi
  if [ "$actual" = "$expected" ]; then
    printf 'ok    %s\n' "$name"
  else
    printf 'FAIL  %s (expected %s, got %s)\n' "$name" "$expected" "$actual"
    failures=$((failures + 1))
  fi
}
shell() { printf '{"tool_name":"Bash","tool_input":{"command":"%s","description":"test"}}' "$1"; }
tool() { printf '{"tool_name":"%s","tool_input":{"%s":"%s"}}' "$1" "$2" "$3"; }

# On the main branch
expect block "commit on main" "$(shell 'git commit -m \"feat: x\"')"
expect block "push from main" "$(shell 'git push')"
expect block "merge on main" "$(shell 'git merge slice/s1-x')"
expect block "slice merge on main, merge by the maintainer" "$(shell 'git merge --no-ff --no-edit slice/s1-x')"
expect allow "fast-forward pull on main" "$(shell 'git pull --ff-only')"
expect allow "create a slice branch" "$(shell 'git switch -c slice/s1-x')"

git -C "$project" switch -q -c slice/s1-x

# On a slice branch
expect allow "commit on a slice branch" "$(shell 'git commit -m \"feat(api): add x\" -m \"Refs: S1-T1\"')"
expect allow "push the slice branch" "$(shell 'git push -u origin slice/s1-x')"
expect allow "push a branch whose name starts with main" "$(shell 'git push origin maintenance-x')"
expect allow "push with --follow-tags" "$(shell 'git push --follow-tags')"
expect block "push to main by name" "$(shell 'git push origin main')"
expect block "push to main by refspec" "$(shell 'git push origin HEAD:main')"
expect block "force push" "$(shell 'git push --force origin slice/s1-x')"
expect block "force push -f" "$(shell 'git push -f')"
expect block "force push with +refspec" "$(shell 'git push origin +slice/s1-x')"
expect block "force push with lease" "$(shell 'git push --force-with-lease')"

# Destructive commands
expect block "reset --hard" "$(shell 'git reset --hard HEAD~1')"
expect block "git clean" "$(shell 'git clean -fd')"
expect block "branch -D" "$(shell 'git branch -D old')"
expect allow "branch -d (merged only)" "$(shell 'git branch -d old')"
expect block "checkout -- ." "$(shell 'git checkout -- .')"
expect allow "checkout -b" "$(shell 'git checkout -b feat/x')"
expect block "stash drop" "$(shell 'git stash drop')"
expect block "rm -rf" "$(shell 'rm -rf build')"
expect block "Remove-Item -Recurse" '{"tool_name":"PowerShell","tool_input":{"command":"Remove-Item build -Recurse -Force"}}'

# Protected paths
expect block "read .env from the shell" "$(shell 'cat .env')"
expect allow "read .env.example from the shell" "$(shell 'cat .env.example')"
expect block "read .env.local from the shell" "$(shell 'cat .env.local')"
expect block "list a protected folder" "$(shell 'ls data/')"
expect allow "folder whose name ends like a protected one" "$(shell 'ls metadata/')"
expect allow "file whose name starts like a protected folder" "$(shell 'ls database')"
expect block "Read .env (Windows path)" "$(tool Read file_path 'C:\\proj\\.env')"
expect allow "Read .env.example (Windows path)" "$(tool Read file_path 'C:\\proj\\.env.example')"
expect block "Read inside a protected folder (Windows path)" "$(tool Read file_path 'C:\\proj\\data\\cards.db')"
expect block "Edit inside a folder/** entry" "$(tool Edit file_path '/proj/secrets/key.pem')"
expect allow "Edit .gitignore" "$(tool Edit file_path '/proj/.gitignore')"
expect allow "Grep in a normal folder" "$(tool Grep path 'src')"
expect block "Grep in a protected folder" "$(tool Grep path 'data/')"

# Hash-only commands on protected paths
expect allow "sha256sum of a protected file" "$(shell 'sha256sum data/raw/harvest.parquet')"
expect allow "git hash-object of a protected file" "$(shell 'git hash-object -- data/raw/harvest.parquet')"
expect allow "shasum -a 256 of a protected file" "$(shell 'shasum -a 256 data/raw/harvest.parquet')"
expect allow "Get-FileHash of a protected file" '{"tool_name":"PowerShell","tool_input":{"command":"Get-FileHash data/raw/harvest.parquet"}}'
expect block "git hash-object -w stores the content" "$(shell 'git hash-object -w data/raw/harvest.parquet')"
expect block "hash chained with a read" "$(shell 'sha256sum data/raw/harvest.parquet; cat data/raw/harvest.parquet')"
expect block "hash piped" "$(shell 'sha256sum data/raw/harvest.parquet | head')"
expect block "hash with a subshell" "$(shell 'sha256sum $(cat data/raw/list)')"
expect block "hash of .env through a glob" "$(shell 'sha256sum .env && cat .env')"

# Exact commands.eval entries on protected paths
expect allow "eval command, quoted in the config" "$(shell 'python -m evals.run --data data/raw/harvest.parquet')"
expect allow "eval command, unquoted with a comment" "$(shell 'python evals/rag.py --set data/raw/faq.jsonl')"
expect allow "eval command with surrounding spaces" "$(shell '  python -m evals.run --data data/raw/harvest.parquet ')"
expect block "eval command with something appended" "$(shell 'python -m evals.run --data data/raw/harvest.parquet && cat data/raw/harvest.parquet')"
expect block "another command on the eval data" "$(shell 'head data/raw/harvest.parquet')"
expect block "eval command still cannot force-push" "$(shell 'git push --force')"

# The pilot's local merge (git.merge: agent-local, no remote)
pilot="$work/pilot"
mkdir -p "$pilot/spekko"
git -C "$pilot" init -q -b main
git -C "$pilot" -c user.name=test -c user.email=test@example.com commit -q --allow-empty -m init
cat > "$pilot/spekko/config.yaml" <<'EOF'
git:
  main_branch: main
  slice_branch: "slice/s{n}-{name}"
  merge: agent-local   # the pilot merges locally
EOF
expect allow "pilot merges a slice on main" "$(shell 'git merge --no-ff --no-edit slice/s1-x')" "$pilot"
expect block "pilot merge without --no-edit" "$(shell 'git merge --no-ff slice/s1-x')" "$pilot"
expect block "pilot merge of another branch" "$(shell 'git merge --no-ff --no-edit feat/x')" "$pilot"
expect block "pilot merge chained with a push" "$(shell 'git merge --no-ff --no-edit slice/s1-x && git push')" "$pilot"
expect block "pilot commit on main" "$(shell 'git commit -m \"feat: x\"')" "$pilot"
expect block "pilot still cannot reset" "$(shell 'git reset --hard HEAD~1')" "$pilot"
git -C "$pilot" remote add origin https://example.com/repo.git
expect block "pilot merge with a remote" "$(shell 'git merge --no-ff --no-edit slice/s1-x')" "$pilot"

# Projects without Spekko are left alone
expect allow "project without spekko/config.yaml" "$(shell 'git push --force')" "$work"

if [ "$failures" -gt 0 ]; then
  printf '\n%d failing case(s)\n' "$failures"
  exit 1
fi
printf '\nall cases pass\n'
