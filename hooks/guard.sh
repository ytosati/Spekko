#!/usr/bin/env bash
# Spekko guard (PreToolUse): blocks access to protected paths, destructive Git
# and shell commands, and commits, merges or pushes on the main branch (except
# the pilot's local merge of a slice, with git.merge: agent-local and no remote).
# Acts only in projects that have spekko/config.yaml. Exit 2 blocks the call.
#
# It runs before every tool call, so it starts as few processes as it can
# (process creation is slow on Windows): bash regular expressions instead of
# grep and sed, one awk for the config, and .git/HEAD read directly.

IFS= read -r -d '' payload
dir="${CLAUDE_PROJECT_DIR:-$PWD}"
config="$dir/spekko/config.yaml"
[[ -f $config ]] || exit 0

block() {
  printf 'Blocked by the Spekko guard: %s.\n' "$1" >&2
  exit 2
}

# Reads a JSON string field of the payload into the variable named by $2.
field() {
  local re="\"$1\"[[:space:]]*:[[:space:]]*\"(([^\"\\\\]|\\\\.)*)\""
  if [[ $payload =~ $re ]]; then
    printf -v "$2" '%s' "${BASH_REMATCH[1]}"
  else
    printf -v "$2" '%s' ''
  fi
}

# Escapes the characters of $1 that have a meaning in a regular expression.
regex_escape() {
  local text=$1 out='' char i
  for ((i = 0; i < ${#text}; i++)); do
    char=${text:i:1}
    case $char in
      '[' | ']' | '\' | '.' | '*' | '^' | '$' | '(' | ')' | '+' | '?' | '{' | '}' | '|') out+="\\$char" ;;
      *) out+=$char ;;
    esac
  done
  REPLY=$out
}

field command command
field file_path file_path
field notebook_path notebook_path
field path search_path
target="$command $file_path $notebook_path $search_path"

# The command as typed: JSON escapes removed, surrounding spaces trimmed.
plain=${command//\\\\/$'\001'}
plain=${plain//\\\"/\"}
plain=${plain//$'\001'/\\}
plain=${plain#"${plain%%[![:space:]]*}"}
plain=${plain%"${plain##*[![:space:]]}"}

# Config: protected paths (P), commands.eval entries (E), main branch (M),
# git.merge (G), and the slice branch prefix (S).
parsed=$(awk '
  function unquote(v) {
    if (v ~ /^"/) { sub(/^"/, "", v); sub(/"[^"]*$/, "", v); gsub(/\\"/, "\"", v) }
    else if (v ~ /^\047/) { sub(/^\047/, "", v); sub(/\047[^\047]*$/, "", v) }
    else { sub(/[[:space:]]+#.*$/, "", v) }
    sub(/[[:space:]]+$/, "", v)
    return v
  }
  /^[^[:space:]#]/ { section = $0; sub(/:.*/, "", section); key = ""; next }
  section == "protected_paths" && /^[[:space:]]*-[[:space:]]*/ {
    v = $0; sub(/^[[:space:]]*-[[:space:]]*/, "", v); v = unquote(v)
    if (v != "") print "P\t" v
    next
  }
  section == "commands" && /^  [^[:space:]#-][^:]*:/ {
    key = $0; sub(/^  /, "", key); sub(/:.*/, "", key); next
  }
  section == "commands" && key == "eval" && /run:/ {
    v = $0; sub(/^[^r]*run:[[:space:]]*/, "", v); v = unquote(v)
    if (v != "") print "E\t" v
    next
  }
  section == "git" && /^[[:space:]]+main_branch:/ {
    v = $0; sub(/^[[:space:]]+main_branch:[[:space:]]*/, "", v); v = unquote(v)
    if (v != "") print "M\t" v
  }
  section == "git" && /^[[:space:]]+merge:/ {
    v = $0; sub(/^[[:space:]]+merge:[[:space:]]*/, "", v); v = unquote(v)
    if (v != "") print "G\t" v
  }
  section == "git" && /^[[:space:]]+slice_branch:/ {
    v = $0; sub(/^[[:space:]]+slice_branch:[[:space:]]*/, "", v); v = unquote(v)
    sub(/\{.*$/, "", v)
    if (v != "") print "S\t" v
  }' "$config")

main=main
merge_mode=maintainer
slice_prefix=slice/
protected=()
eval_entries=()
while IFS=$'\t' read -r tag value; do
  case $tag in
    P) protected+=("$value") ;;
    E) eval_entries+=("$value") ;;
    M) main=$value ;;
    G) merge_mode=$value ;;
    S) slice_prefix=$value ;;
  esac
done <<< "$parsed"

# A single hash-only command never shows the content of what it reads.
hash_only() {
  case $plain in
    *[\;\&\|\<\>\`]* | *'$('* | *'${'*) return 1 ;;
  esac
  local words
  set -f
  words=($plain)
  set +f
  set -- "${words[@]}"
  case $1 in
    Get-FileHash | get-filehash) return 0 ;;
    sha256sum) shift ;;
    shasum) [[ $2 == -a && $3 == 256 ]] || return 1; shift 3 ;;
    git) [[ $2 == hash-object ]] || return 1; shift 2 ;;
    *) return 1 ;;
  esac
  [[ $1 == -- ]] && shift
  (($# > 0)) || return 1
  local argument
  for argument in "$@"; do
    [[ $argument == -* ]] && return 1
  done
  return 0
}

# An exact commands.eval entry may read protected data: the agent runs it but
# never reads the data itself.
exact_eval() {
  local entry
  for entry in "${eval_entries[@]}"; do
    [[ $plain == "$entry" ]] && return 0
  done
  return 1
}

if ! [[ -n $plain ]] || ! { hash_only || exact_eval; }; then
  boundary='(^|[[:space:]/\\"'"'"'=:])'
  for entry in "${protected[@]}"; do
    is_dir=0
    case $entry in
      */\*\*) entry=${entry%/\*\*}; is_dir=1 ;;
      */) entry=${entry%/}; is_dir=1 ;;
    esac
    regex_escape "$entry"
    if ((is_dir)); then
      pattern="${boundary}${REPLY}[/\\\\]"
    else
      pattern="${boundary}${REPLY}(\$|[^[:alnum:]_.-])"
    fi
    if [[ $target =~ $pattern ]]; then
      block "the call touches the protected path '$entry' (spekko/config.yaml, protected_paths)"
    fi
  done
fi

[[ -n $command ]] || exit 0

check() {
  if [[ $command =~ $1 ]]; then block "$2"; fi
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

regex_escape "$main"
main_pattern=$REPLY
check "git[^|;&]*[[:space:]]push[^|;&]*[[:space:]:]${main_pattern}([[:space:]]|\$)" \
  "pushing to '$main' is the maintainer's action; push the slice branch instead"

# The pilot's local merge: exactly "git merge --no-ff --no-edit <slice branch>"
# on the main branch, with git.merge: agent-local and no remote.
local_merge() {
  [[ $merge_mode == agent-local ]] || return 1
  regex_escape "$slice_prefix"
  local pattern="^git[[:space:]]+merge[[:space:]]+--no-ff[[:space:]]+--no-edit[[:space:]]+${REPLY}[A-Za-z0-9._/-]+\$"
  [[ $plain =~ $pattern ]] || return 1
  local line
  if [[ -f $dir/.git/config ]]; then
    while IFS= read -r line; do
      [[ $line == '[remote '* ]] && return 1
    done < "$dir/.git/config"
  else
    [[ -z $(git -C "$dir" remote 2>/dev/null) ]] || return 1
  fi
  return 0
}

if [[ $command =~ git[^|\;\&]*[[:space:]](commit|merge|rebase|cherry-pick|push|revert)([[:space:]]|$) ]]; then
  current=''
  if [[ -f $dir/.git/HEAD ]]; then
    IFS= read -r head < "$dir/.git/HEAD"
    [[ $head == 'ref: refs/heads/'* ]] && current=${head#ref: refs/heads/}
  else
    current=$(git -C "$dir" rev-parse --abbrev-ref HEAD 2>/dev/null)
  fi
  if [[ $current == "$main" ]] && ! local_merge; then
    block "the current branch is '$main'; create or switch to a slice or work branch first (in a separate command)"
  fi
fi

exit 0
