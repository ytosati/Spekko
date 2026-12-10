#!/usr/bin/env bash
# Spekko guard (PreToolUse): blocks access to protected paths, destructive Git
# and shell commands, and commits, merges or pushes on the main branch.
# Acts only in projects that have spekko/config.yaml. Exit 2 blocks the call.

payload=$(cat)
dir="${CLAUDE_PROJECT_DIR:-$PWD}"
config="$dir/spekko/config.yaml"
[ -f "$config" ] || exit 0

# Uses sed instead of a JSON parser so the hook needs nothing beyond Git Bash.
field() {
  printf '%s' "$payload" |
    sed -nE "s/.*\"$1\"[[:space:]]*:[[:space:]]*\"(([^\"\\\\]|\\\\.)*)\".*/\\1/p" |
    head -n 1
}

block() {
  printf 'Blocked by the Spekko guard: %s.\n' "$1" >&2
  exit 2
}

command=$(field command)
path="$(field file_path) $(field notebook_path) $(field path)"
target="$command $path"

# Protected paths: the simple "- item" list under protected_paths in the config.
protected=$(awk '
  /^protected_paths:/ { inside = 1; next }
  inside && /^[^[:space:]#]/ { inside = 0 }
  inside && /^[[:space:]]*-[[:space:]]*/ {
    sub(/^[[:space:]]*-[[:space:]]*/, "")
    sub(/[[:space:]]+#.*$/, "")
    gsub(/^["\047]|["\047]$/, "")
    if (length($0) > 0) print
  }' "$config")

boundary='(^|[[:space:]/\\"'"'"'=:])'
while IFS= read -r entry; do
  [ -n "$entry" ] || continue
  is_dir=0
  case "$entry" in
    */\*\*) entry=${entry%/\*\*}; is_dir=1 ;;
    */) entry=${entry%/}; is_dir=1 ;;
  esac
  escaped=$(printf '%s' "$entry" | sed 's/[][\.*^$()+?{}|]/\\&/g')
  if [ "$is_dir" -eq 1 ]; then
    pattern="${boundary}${escaped}[/\\\\]"
  else
    pattern="${boundary}${escaped}(\$|[^[:alnum:]_.-])"
  fi
  if printf '%s' "$target" | grep -Eq -- "$pattern"; then
    block "the call touches the protected path '$entry' (spekko/config.yaml, protected_paths)"
  fi
done <<EOF
$protected
EOF

[ -n "$command" ] || exit 0

check() {
  if printf '%s' "$command" | grep -Eq -- "$1"; then block "$2"; fi
}

check 'git[^|;&]*[[:space:]]push[^|;&]*([[:space:]]--force|[[:space:]]-f([[:space:]]|$)|[[:space:]]\+[^[:space:]])' \
  "force-pushing is not allowed"
check 'git[^|;&]*[[:space:]]reset[^|;&]*--hard' "git reset --hard discards work"
check 'git[^|;&]*[[:space:]]clean([[:space:]]|$)' "git clean deletes untracked files"
check 'git[^|;&]*[[:space:]]branch[^|;&]*[[:space:]]-D([[:space:]]|$)' "deleting branches needs the maintainer"
check 'git[^|;&]*[[:space:]]checkout[[:space:]]+(--[[:space:]]|\.([[:space:]]|$))' "git checkout over the working tree discards work"
check 'git[^|;&]*[[:space:]]stash[[:space:]]+(drop|clear)' "dropping stashes discards work"
check '(^|[[:space:];&|])rm[[:space:]]+-[[:alpha:]]*r' "recursive deletion is not allowed"
check '[Rr][Ee][Mm][Oo][Vv][Ee]-[Ii][Tt][Ee][Mm][^|;&]*-[Rr][Ee][Cc][Uu][Rr][Ss][Ee]' "recursive deletion is not allowed"

main=$(sed -nE 's/^[[:space:]]+main_branch:[[:space:]]*"?([^"#[:space:]]+)"?.*/\1/p' "$config" | head -n 1)
main=${main:-main}
current=$(git -C "$dir" rev-parse --abbrev-ref HEAD 2>/dev/null)

if printf '%s' "$command" | grep -Eq -- "git[^|;&]*[[:space:]]push[^|;&]*[[:space:]:]$main([[:space:]]|\$)"; then
  block "pushing to '$main' is the maintainer's action; push the slice branch instead"
fi

if [ "$current" = "$main" ]; then
  if printf '%s' "$command" | grep -Eq -- 'git[^|;&]*[[:space:]](commit|merge|rebase|cherry-pick|push|revert)([[:space:]]|$)'; then
    block "the current branch is '$main'; create or switch to a slice or work branch first (in a separate command)"
  fi
fi

exit 0
