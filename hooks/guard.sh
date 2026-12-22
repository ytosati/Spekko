#!/usr/bin/env bash
# Spekko guard (PreToolUse): blocks access to protected paths, destructive Git
# and shell commands, and commits, merges or pushes on the main branch. In
# `result` mode the agent may merge a work branch, in one exact form; the guard
# cannot tell whether the maintainer accepted it.
# Acts only in projects that have spekko/config.yaml. Exit 2 blocks the call.
# It stops accidents; it reads the command as text and is not a sandbox.
#
# It runs before every tool call and process creation is slow on Windows, so
# the common path starts no process: the config, the payload and .git/HEAD are
# read with bash alone.

IFS= read -r -d '' payload
dir="${CLAUDE_PROJECT_DIR:-$PWD}"
config="$dir/spekko/config.yaml"
[[ -f $config ]] || exit 0

nl=$'\n'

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

# The value of a YAML scalar: quotes, comment and trailing spaces removed.
unquote() {
  REPLY=$1
  case $REPLY in
    \"*) REPLY=${REPLY#\"}; REPLY=${REPLY%\"*}; REPLY=${REPLY//\\\"/\"} ;;
    \'*) REPLY=${REPLY#\'}; REPLY=${REPLY%\'*} ;;
    \#*) REPLY='' ;;
    *) REPLY=${REPLY%%[[:space:]]#*} ;;
  esac
  REPLY=${REPLY%"${REPLY##*[![:space:]]}"}
}

field tool_name tool_name
field command command
field file_path file_path
field notebook_path notebook_path
field path search_path

# The command as typed: JSON escapes removed, continued lines joined,
# surrounding spaces trimmed.
plain=${command//\\\\/$'\001'}
plain=${plain//\\n/$nl}
plain=${plain//\\r/}
plain=${plain//\\t/ }
plain=${plain//\\\"/\"}
plain=${plain//$'\001'/\\}
plain=${plain//\\$nl/ }
# In PowerShell, a backtick at the end of a line continues it.
[[ $tool_name == PowerShell ]] && plain=${plain//\`$nl/ }
plain=${plain#"${plain%%[![:space:]]*}"}
plain=${plain%"${plain##*[![:space:]]}"}

# Config: mode, protected paths, commands.eval entries, main branch. The
# personal file is read last: its values win, and its lists add to the others.
main=main
mode=code
protected=()
eval_entries=()
skip_line='^[[:space:]]*(#|$)'
section_line='^[^[:space:]-]'
item_line='^[[:space:]]*-[[:space:]]*(.*)$'
command_line='^[[:space:]][[:space:]]([^[:space:]-][^:]*):'
eval_line='run:[[:space:]]*(.*)$'
main_line='^[[:space:]]+main_branch:[[:space:]]*(.*)$'
mode_line='^mode:[[:space:]]*["'"'"']?([a-z]+)'
for file in "$config" "$dir/spekko/config.local.yaml"; do
  [[ -f $file ]] || continue
  section=''
  key=''
  while IFS= read -r line || [[ -n $line ]]; do
    [[ $line =~ $skip_line ]] && continue
    if [[ $line =~ $section_line ]]; then
      section=${line%%:*}
      key=''
      [[ $line =~ $mode_line ]] && mode=${BASH_REMATCH[1]}
      continue
    fi
    case $section in
      protected_paths)
        if [[ $line =~ $item_line ]]; then
          unquote "${BASH_REMATCH[1]}"
          [[ -n $REPLY ]] && protected+=("$REPLY")
        fi
        ;;
      commands)
        if [[ $line =~ $command_line ]]; then
          key=${BASH_REMATCH[1]}
        elif [[ $key == eval && $line =~ $eval_line ]]; then
          unquote "${BASH_REMATCH[1]}"
          [[ -n $REPLY ]] && eval_entries+=("$REPLY")
        fi
        ;;
      git)
        if [[ $line =~ $main_line ]]; then
          unquote "${BASH_REMATCH[1]}"
          [[ -n $REPLY ]] && main=$REPLY
        fi
        ;;
    esac
  done < "$file"
done

# A single hash-only command never shows the content of what it reads.
hash_only() {
  case $plain in
    *[\;\&\|\<\>\`]* | *"$nl"* | *'$('* | *'${'*) return 1 ;;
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

# Removes the text of commit messages and pull requests from $scan: it is only
# recorded, so it may name a protected path or a blocked command. Only literal
# text goes: a message with a substitution stays, and so does anything whose
# quotes this simple reading cannot follow.
drop_messages() {
  local before="([^\"'\\\\]|\"[^\"\\\\\$\`]*\"|'[^']*')*"
  local words="[^|;&\"'${nl}]*[[:blank:]]"
  local opening="^(${before}(git${words}commit${words}(-[[:alpha:]]*m|--message)|gh${words}pr[[:blank:]]+(create|edit)${words}(-b|-t|--body|--title))[[:blank:]=]*)"
  local literal="${opening}(\"[^\"\\\\\$\`]*\"|'[^']*')"
  local heredoc="${opening}\"\\\$\\(cat <<'([[:alnum:]_]+)'${nl}"
  local start rest end
  while :; do
    if [[ $scan =~ $literal ]]; then
      scan=${BASH_REMATCH[1]}${scan:${#BASH_REMATCH[0]}}
    elif [[ $scan =~ $heredoc ]]; then
      start=${BASH_REMATCH[1]}
      end=$nl${BASH_REMATCH[7]}$nl
      rest=$nl${scan:${#BASH_REMATCH[0]}}
      [[ $rest == *"$end"* ]] || return
      rest=${rest#*"$end"}
      [[ $rest =~ ^[[:space:]]*\)\" ]] || return
      scan=$start${rest:${#BASH_REMATCH[0]}}
    else
      return
    fi
  done
}

scan=$plain
[[ $scan == *git*commit* || $scan == *gh*pr* ]] && drop_messages

if [[ -z $plain ]] || ! { hash_only || exact_eval; }; then
  target="$scan $file_path $notebook_path $search_path"
  boundary='(^|[[:space:]/\\"'"'"'=:<>@(,{;|&`])'
  any_name='[^][:space:]/\\"'"'"']*'
  for entry in "${protected[@]}"; do
    is_dir=0
    case $entry in
      */\*\*) entry=${entry%/\*\*}; is_dir=1 ;;
      */) entry=${entry%/}; is_dir=1 ;;
    esac
    entry=${entry#\*\*/}
    regex_escape "$entry"
    REPLY=${REPLY//\\\*/$any_name}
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
  if [[ $scan =~ $1 ]]; then block "$2"; fi
}

# Pieces of the patterns: the rest of one simple command, and the end of a word.
rest="[^|;&${nl}]*"
end='([[:space:];&|)]|$)'

check "git${rest}[[:blank:]]push${rest}([[:blank:]]--force|[[:blank:]]-[[:alpha:]]*f[[:alpha:]]*${end}|[[:blank:]][\"']?\\+[^[:space:]])" \
  "force-pushing is not allowed"
check "git${rest}[[:blank:]]reset${rest}--hard" "git reset --hard discards work"
check "git${rest}[[:blank:]]clean${end}" "git clean deletes untracked files"
check "git${rest}[[:blank:]]branch${rest}[[:blank:]]-D${end}" "deleting branches needs the maintainer"
check "git${rest}[[:blank:]]checkout[[:blank:]]+(--[[:blank:]]|\\.${end})" "git checkout over the working tree discards work"
check "git${rest}[[:blank:]]stash[[:blank:]]+(drop|clear)" "dropping stashes discards work"
check '(^|[[:space:];&|(])rm[[:blank:]]+(-[^[:space:]]+[[:blank:]]+)*(-[[:alpha:]]*[rR]|--recursive)' "recursive deletion is not allowed"
check "[Rr][Ee][Mm][Oo][Vv][Ee]-[Ii][Tt][Ee][Mm]${rest}-[Rr][Ee][Cc][Uu][Rr][Ss][Ee]" "recursive deletion is not allowed"

regex_escape "$main"
main_pattern=$REPLY
check "git${rest}[[:blank:]]push${rest}[[:blank:]:\"'](refs/)?(heads/)?${main_pattern}([[:space:]\"';&|)]|\$)" \
  "pushing to '$main' is not allowed; push the work branch instead"
check "git${rest}[[:blank:]]push${rest}[[:blank:]]--(all|branches|mirror)${end}" \
  "it pushes every branch, '$main' included; push the work branch by name"

writes="git${rest}[[:blank:]](commit|merge|rebase|cherry-pick|push|revert)${end}"
moves="git${rest}[[:blank:]](switch|checkout)([[:blank:]]+-[^[:space:]]+)*[[:blank:]]+[\"']?${main_pattern}[\"']?"
moves+="([[:blank:]]+(-[^[:space:]]+|[0-9]*>[^;|[:space:]]*))*[[:blank:]]*[;&|)${nl}]"
check "${moves}.*${writes}" \
  "the command switches to '$main' and writes to it; create or switch to a work branch first (in a separate command)"

pr_merge="gh${rest}[[:blank:]]pr[[:blank:]]+merge"
if [[ $mode != result ]]; then
  check "${pr_merge}${end}" "in code mode, merging the pull request is the maintainer's action"
elif ! [[ $plain =~ ^gh\ pr\ merge\ --merge(\ [[:alnum:]][[:alnum:]._/-]*)?$ ]]; then
  check "${pr_merge}${end}" "a pull request is merged only with 'gh pr merge --merge <number>', alone"
fi

# Pulling another branch into the main one is a merge too.
pulled=''
if [[ $scan =~ git${rest}[[:blank:]]pull([[:blank:]]+-[^[:space:]]+)*[[:blank:]]+[^[:space:]\;\&\|-][^[:space:]\;\&\|]*[[:blank:]]+([^[:space:]\;\&\|\)]+) ]]; then
  pulled=${BASH_REMATCH[2]//[\"\']/}
  [[ $pulled == "$main" || $pulled == [0-9]*\>* || $pulled == \>* || $pulled == -* ]] && pulled=''
fi
if [[ -n $pulled ]]; then
  check "${moves}.*git${rest}[[:blank:]]pull${end}" "it merges '$pulled' into '$main'"
fi

if [[ $scan =~ $writes || -n $pulled ]]; then
  current=''
  if [[ -f $dir/.git/HEAD ]]; then
    IFS= read -r head < "$dir/.git/HEAD"
    [[ $head == 'ref: refs/heads/'* ]] && current=${head#ref: refs/heads/}
  else
    current=$(git -C "$dir" rev-parse --abbrev-ref HEAD 2>/dev/null)
  fi
  save_line='^git merge --no-ff --no-edit [[:alnum:]][[:alnum:]._/-]*$'
  if [[ $current == "$main" && $plain != 'git merge --abort' ]] &&
    ! [[ $mode == result && $plain =~ $save_line ]]; then
    block "the current branch is '$main'; create or switch to a work branch first (in a separate command)"
  fi
fi

exit 0
