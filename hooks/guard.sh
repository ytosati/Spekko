#!/usr/bin/env bash
# Spekko guard (PreToolUse): blocks access to protected paths, destructive Git
# and shell commands, and commits, merges or pushes on the main branch. In
# `result` mode the agent may merge a work branch, in one exact form; the guard
# cannot tell whether the maintainer accepted it.
# Acts in every project with spekko/config.yaml that the call reaches: the
# session's own, the ones its commands run in, and the ones its paths lead to.
# Exit 2 blocks the call.
# It stops accidents; it reads the command as text and is not a sandbox.
#
# It runs before every tool call and process creation is slow on Windows, so
# the common path starts no process: the config, the payload and .git/HEAD are
# read with bash alone. "${text#*"$x"}" is slow on long texts: use after().

IFS= read -r -d '' payload
nl=$'\n'

# What follows the first $2 in $1.
after() {
  local before=${1%%"$2"*}
  REPLY=${1:${#before}+${#2}}
}

# Reads a JSON string field, still escaped, into the variable named by $2.
field() {
  local key="\"$1\"[[:space:]]*:[[:space:]]*\"" value=''
  if [[ $payload == *"\"$1\""* && $payload =~ $key ]]; then
    after "$payload" "${BASH_REMATCH[0]}"
    value=$REPLY
    [[ -n $3 ]] && value=${value:0:$3}
    value=${value//\\\\/$'\001'}
    value=${value//\\\"/$'\002'}
    value=${value%%\"*}
    value=${value//$'\002'/\\\"}
    value=${value//$'\001'/\\\\}
  fi
  printf -v "$2" '%s' "$value"
}

field cwd cwd 4096
field tool_name tool_name 200
field command command
field file_path file_path 4096
field notebook_path notebook_path 4096
field path search_path 4096

block() {
  local where=''
  [[ $root == "$session_root" ]] || where=" (project: $root)"
  printf 'Blocked by the Spekko guard: %s%s.\n' "$1" "$where" >&2
  exit 2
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

# ---- The command as text ----

# As typed: JSON escapes removed, continued lines joined, surrounding spaces
# trimmed.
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

# How a skill finds out whether the guard is active (operating rules).
[[ $plain == 'echo spekko-guard-check' ]] && block "this is the check, and the guard is active"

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
      after "$rest" "$end"
      rest=$REPLY
      [[ $rest =~ ^[[:space:]]*\)\" ]] || return
      scan=$start${rest:${#BASH_REMATCH[0]}}
    else
      return
    fi
  done
}

scan=$plain
[[ $scan == *git*commit* || $scan == *gh*pr* ]] && drop_messages

# ---- Folders and projects ----

# Turns the path $1, read from the folder $2, into an absolute one with forward
# slashes and without "..".
resolve() {
  local path=${1//\\ / }
  path=${path//\\\\//}
  path=${path//\\//}
  case $path in
    '~' | '~/'*) path=$HOME${path#'~'} ;;
    /* | [A-Za-z]:*) ;;
    *) path=$2/$path ;;
  esac
  # Git Bash writes C:/x as /c/x.
  [[ $OSTYPE == msys* && $path =~ ^/([A-Za-z])(/.*)?$ ]] && path=${BASH_REMATCH[1]}:${BASH_REMATCH[2]}
  while [[ $path == */./* ]]; do path=${path%%/./*}/${path#*/./}; done
  path=${path%/.}
  while [[ $path =~ ^(.*)/[^/]*[^/.][^/]*/\.\.(/.*)?$ ]]; do
    path=${BASH_REMATCH[1]}${BASH_REMATCH[2]}
  done
  [[ $path == ?*/ ]] && path=${path%/}
  REPLY=$path
}

# The Spekko project that holds the absolute path $1, or nothing. $walked keeps
# the answer for each folder already seen.
walked=$nl
project_of() {
  local path=$1 seen='' found=''
  while [[ -n $path ]]; do
    if [[ $walked == *"$nl$path>"* ]]; then
      after "$walked" "$nl$path>"
      found=${REPLY%%"$nl"*}
      break
    fi
    seen+=$path$nl
    if [[ -f $path/spekko/config.yaml ]]; then
      found=$path
      break
    fi
    [[ $path == */* ]] || break
    path=${path%/*}
  done
  while [[ -n $seen ]]; do
    walked+="${seen%%"$nl"*}>$found$nl"
    seen=${seen#*"$nl"}
  done
  REPLY=$found
}

# The Spekko project whose branch a Git command run in the folder $1 changes. A
# repository inside a project is not the project; one around it is.
git_project_of() {
  local path=$1
  while [[ -n $path ]]; do
    if [[ -f $path/spekko/config.yaml ]]; then
      REPLY=$path
      return
    fi
    if [[ -e $path/.git ]]; then
      REPLY=''
      [[ $session_root == "$path"/* ]] && REPLY=$session_root
      return
    fi
    [[ $path == */* ]] || break
    path=${path%/*}
  done
  REPLY=''
}

# The projects to check and, for each, what to check: the commands that run in
# it, the ones that name it, the paths in it, and the Git commands on its branch.
roots=()
runs=()
aims=()
paths=()
gits=()
note() {
  local i
  for ((i = 0; i < ${#roots[@]}; i++)); do
    [[ ${roots[i]} == "$2" ]] && break
  done
  roots[i]=$2
  case $1 in
    runs) runs[i]+=$3$nl ;;
    aims) aims[i]+=$3$nl ;;
    paths) paths[i]+=" $3" ;;
    gits) gits[i]+="$3;" ;;
  esac
}

# Adds the project that holds the path $1, with the path as seen from it.
note_path() {
  project_of "$1"
  [[ -n $REPLY ]] || return 1
  local project=$REPLY inside=${1#"$REPLY"}
  note paths "$project" "${inside#/}"
  REPLY=$project
}

resolve "${CLAUDE_PROJECT_DIR:-$PWD}" "$PWD"
session=$REPLY
project_of "$session"
session_root=$REPLY
[[ -n $session_root ]] && note session "$session_root"
here=$session
if [[ -n $cwd ]]; then
  resolve "$cwd" "$session"
  here=$REPLY
fi

for path in "$file_path" "$notebook_path" "$search_path"; do
  [[ -n $path ]] || continue
  resolve "$path" "$here"
  note_path "$REPLY"
done

# ---- Following the command ----
#
# walk() goes through the simple commands in order and keeps in $here the folder
# each one runs in; empty when it depends on something only the shell knows.

rest="[^|;&${nl}]*"
end='([[:space:];&|)]|$)'
word="(\"[^\"${nl}]*\"|'[^'${nl}]*'|\\\\.|[^][:space:];&|\"'()<>\\\\])+"
simple="^(([^\\\\\"';&|()${nl}]|\\\\.|>&[0-9-]|&>|\"([^\"\\\\]|\\\\.)*\"|'[^']*')*)(&&|\\|\\||[;&|()${nl}]|\$)"
lead="^(\\{|!|if|then|else|elif|do|while|until|time|sudo|command|builtin|exec|env|export|[[:alpha:]_][[:alnum:]_]*=(${word})?)[[:space:]]+"
script="^(bash|sh|zsh|pwsh|powershell)(\\.exe)?([[:space:]]+-[^[:space:]]+)*[[:space:]]+-([[:alpha:]]*c|[Cc]ommand)[[:space:]]+([\"'])"
shell_input='^(bash|sh|zsh|ssh|pwsh|powershell)([[:space:]]|$)'
move='^([Cc][Dd]|[Cc]hdir|sl|[Ss]et-[Ll]ocation|[Pp]ushd|[Pp]ush-[Ll]ocation)([[:space:]]|$)'
back='^([Pp]opd|[Pp]op-[Ll]ocation)([[:space:]]|$)'
target="^[^[:space:]]+([[:space:]]+(-LiteralPath|-Path|--|-P|-L))*[[:space:]]+(${word})"
elsewhere="git(\\.exe)?([[:blank:]]+-c[[:blank:]]+${word}|[[:blank:]]+--[^[:space:]]+)*[[:blank:]]+-C[[:blank:]]+(${word})"
acts="(git${rest}[[:blank:]](commit|merge|rebase|cherry-pick|push|revert|pull|switch|checkout)|gh${rest}[[:blank:]]pr[[:blank:]]+merge)${end}"
heredoc_word="(^|[^<])<<-?[[:blank:]]*[\"']?([[:alnum:]_]+)"

# Paths that can leave the folder they are read from, and any path.
start='(~|\.\.|\.[/\\]\.\.|[A-Za-z]:)?[/\\]'
body="(\\\\.|[^][:space:]\"';&|<>(),:\`\\\\])*"
leaving="(^|[^[:alnum:]_./\\\\~:-])(\"${start}[^\"${nl}]*\"|'${start}[^'${nl}]*'|${start}${body})"
name="[^][:space:]\"'=(<>,@;&|):/\\\\]*"
any_path="(^|[[:space:]\"'=(<>,@])(\"${start}[^\"${nl}]*\"|'${start}[^'${nl}]*'|\"${name}[/\\\\][^\"${nl}]*\"|'${name}[/\\\\][^'${nl}]*'|([A-Za-z]:|${name})[/\\\\]${body})"

unquote_word() {
  REPLY=$1
  case $REPLY in
    \"*\") REPLY=${REPLY#\"}; REPLY=${REPLY%\"}; REPLY=${REPLY//\"/} ;;
    \'*\') REPLY=${REPLY#\'}; REPLY=${REPLY%\'}; REPLY=${REPLY//\'/} ;;
    *) REPLY=${REPLY//[\"\']/} ;;
  esac
}

# The folder named by the word $1; empty when it cannot be known.
folder_of() {
  unquote_word "$1"
  case $REPLY in
    *[\$\`]*) REPLY='' ;;
    /* | '~'* | [A-Za-z]:*) resolve "$REPLY" "$here" ;;
    *) if [[ -n $here ]]; then resolve "$REPLY" "$here"; else REPLY=''; fi ;;
  esac
}

# Adds the projects that the text $1 names by a path. $looked limits the work.
looked=0
note_names() {
  local left=$1 pattern=$leaving match
  [[ $left == *[/\\]* ]] || return
  project_of "$here"
  [[ -n $REPLY ]] || pattern=$any_path
  while ((looked < 80)) && [[ $left =~ $pattern ]]; do
    looked=$((looked + 1))
    match=${BASH_REMATCH[0]}
    unquote_word "${BASH_REMATCH[2]}"
    local path=$REPLY
    after "$left" "$match"
    left=$REPLY
    [[ ${#path} -gt 260 || $path == [/\\][/\\]* || $path == *[\$\`]* ]] && continue
    [[ -z $here && $path != [/\\~]* && $path != [A-Za-z]:* ]] && continue
    resolve "$path" "$here"
    note_path "$REPLY" && note aims "$REPLY" "$2"
  done
}

work=0
unknown=''
previous=$here
expected=''
outer=()
pushed=()

# From here on the folder is not known: the project left is still a candidate.
lose_folder() {
  project_of "$here"
  [[ -n $REPLY ]] && note candidate "$REPLY"
  here=''
}

# One simple command, $1, and what separates it from the next, $2.
step() {
  local text=$1 folder
  while [[ $text =~ $lead ]]; do text=${text:${#BASH_REMATCH[0]}}; done
  [[ -n $text ]] || return

  if [[ $text =~ $script ]]; then
    local quote=${BASH_REMATCH[5]}
    text=${text:${#BASH_REMATCH[0]}}
    text=${text%"$quote"*}
    [[ $quote == '"' ]] && text=${text//\\\"/\"}
    left="($text)$2$left"
    return
  fi

  if [[ $text =~ $back ]]; then
    if ((${#pushed[@]})); then
      here=${pushed[${#pushed[@]} - 1]}
      unset "pushed[${#pushed[@]}-1]"
    fi
    return
  fi

  if [[ $text =~ $move ]]; then
    [[ $2 == '|' || $2 == '&' ]] && return
    [[ $text == [Pp]ush* ]] && pushed[${#pushed[@]}]=$here
    folder=$HOME
    if [[ $text =~ $target ]]; then
      if [[ ${BASH_REMATCH[3]} == - ]]; then
        folder=$previous
      else
        folder_of "${BASH_REMATCH[3]}"
        folder=$REPLY
      fi
    fi
    previous=$here
    if [[ -z $folder ]]; then
      lose_folder
    elif [[ -d $folder ]]; then
      here=$folder
    else
      # This command may create it. What follows "&&" runs only if it did; after
      # that, the command may be in either folder.
      lose_folder
      if [[ $2 == '&&' ]]; then
        here=$folder
        expected=1
      fi
    fi
    return
  fi

  work=$((work + 1))
  note_names "$text" "$text"
  if [[ -n $here ]]; then
    project_of "$here"
    [[ -n $REPLY && $REPLY != "$session_root" ]] && note runs "$REPLY" "$text"
  fi
  [[ $text == *git* || $text == *gh* ]] || return
  folder=$here
  if [[ $text =~ $elsewhere ]]; then
    folder_of "${BASH_REMATCH[4]}"
    folder=$REPLY
    project_of "$folder"
    [[ -n $REPLY ]] && note aims "$REPLY" "$text"
  fi
  if [[ $text =~ $acts ]]; then
    if [[ -n $folder ]]; then
      git_project_of "$folder"
      [[ -n $REPLY ]] && note gits "$REPLY" "$text"
    else
      unknown+="$text;"
    fi
  fi
}

walk() {
  local left=$1 text separator window heredoc='' count
  if [[ $left == *\$* ]]; then
    left=${left//\$\{CLAUDE_PROJECT_DIR\}/$session}
    left=${left//\$CLAUDE_PROJECT_DIR/$session}
    left=${left//\$env:CLAUDE_PROJECT_DIR/$session}
    left=${left//\$\{HOME\}/$HOME}
    left=${left//\$HOME/$HOME}
  fi
  for ((count = 0; count < 200; count++)); do
    left=${left#"${left%%[![:space:]]*}"}
    [[ -n $left ]] || return
    if [[ $left == '#'* ]]; then
      text=${left%%"$nl"*}
      left=${left:${#text}}
      continue
    fi
    window=${left:0:2000}
    if [[ $window =~ $simple ]]; then
      text=${BASH_REMATCH[1]}
      separator=${BASH_REMATCH[4]}
    else
      # A quote this reading cannot follow: take the whole line.
      text=${left%%"$nl"*}
      separator=$nl
    fi
    left=${left:${#text}+${#separator}}

    # The text of a heredoc is not a command, unless a shell reads it.
    if [[ $text =~ $heredoc_word ]]; then
      heredoc=${BASH_REMATCH[2]}
      [[ $separator == '|' || $text =~ $shell_input ]] && heredoc=''
    fi
    [[ -n $text ]] && step "$text" "$separator"
    if [[ -n $expected && $separator != '&&' ]]; then
      here=''
      expected=''
    fi
    case $separator in
      '(') outer[${#outer[@]}]=$here ;;
      ')')
        if ((${#outer[@]})); then
          here=${outer[${#outer[@]} - 1]}
          unset "outer[${#outer[@]}-1]"
        fi
        ;;
      "$nl")
        if [[ -n $heredoc && $nl$left$nl == *"$nl$heredoc$nl"* ]]; then
          text=$nl$left$nl
          text=${text%%"$nl$heredoc$nl"*}
          note_names "$text" ''
          after "$nl$left$nl" "$nl$heredoc$nl"
          left=$REPLY
        fi
        heredoc=''
        ;;
    esac
  done
  step "$left" "$nl"
}

if [[ -n $scan ]]; then
  walk "$scan"
  # Git in a folder that is not known: any project of this call may be it.
  if [[ -n $unknown ]]; then
    for ((i = 0; i < ${#roots[@]}; i++)); do gits[i]+=$unknown; done
  fi
fi

# ---- Checks ----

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

skip_line='^[[:space:]]*(#|$)'
section_line='^[^[:space:]-]'
item_line='^[[:space:]]*-[[:space:]]*(.*)$'
command_line='^[[:space:]][[:space:]]([^[:space:]-][^:]*):'
eval_line='run:[[:space:]]*(.*)$'
main_line='^[[:space:]]+main_branch:[[:space:]]*(.*)$'
mode_line='^mode:[[:space:]]*["'"'"']?([a-z]+)'

# Reads the config of $root: mode, protected paths, commands.eval entries, main
# branch. The personal file is read last: its values win, and its lists add to
# the others. A worktree does not have one, so that of its main checkout counts.
read_config() {
  local file line section key personal=''
  main=main
  mode=code
  protected=()
  eval_entries=()
  git_dir=$root/.git
  if [[ -f $git_dir ]]; then
    IFS= read -r line < "$git_dir"
    line=${line%$'\r'}
    resolve "${line#gitdir: }" "$root"
    git_dir=$REPLY
    [[ $git_dir == */.git/worktrees/* ]] && personal=${git_dir%/.git/worktrees/*}/spekko/config.local.yaml
  fi
  for file in "$root/spekko/config.yaml" "$personal" "$root/spekko/config.local.yaml"; do
    [[ -n $file && -f $file ]] || continue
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
}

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

# Blocks when $text matches $1.
check() {
  if [[ $text =~ $1 ]]; then block "$2"; fi
}

# $1: the text that must not name a protected path.
check_protected() {
  local boundary='(^|[[:space:]/\\"'"'"'=:<>@(,{;|&`])' any_name='[^][:space:]/\\"'"'"']*'
  local entry is_dir pattern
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
    if [[ $1 =~ $pattern ]]; then
      block "the call touches the protected path '$entry' (spekko/config.yaml, protected_paths)"
    fi
  done
}

# $text: the commands that run in the project or name it.
check_destructive() {
  if [[ $text == *git* ]]; then
    check "git${rest}[[:blank:]]push${rest}([[:blank:]]--force|[[:blank:]]-[[:alpha:]]*f[[:alpha:]]*${end}|[[:blank:]][\"']?\\+[^[:space:]])" \
      "force-pushing is not allowed"
    check "git${rest}[[:blank:]]reset${rest}--hard" "git reset --hard discards work"
    check "git${rest}[[:blank:]]clean${end}" "git clean deletes untracked files"
    check "git${rest}[[:blank:]]branch${rest}[[:blank:]]-D${end}" "deleting branches needs the maintainer"
    check "git${rest}[[:blank:]]checkout[[:blank:]]+(--[[:blank:]]|\\.${end})" "git checkout over the working tree discards work"
    check "git${rest}[[:blank:]]stash[[:blank:]]+(drop|clear)" "dropping stashes discards work"
  fi
  check '(^|[[:space:];&|(])rm[[:blank:]]+(-[^[:space:]]+[[:blank:]]+)*(-[[:alpha:]]*[rR]|--recursive)' "recursive deletion is not allowed"
  check "[Rr][Ee][Mm][Oo][Vv][Ee]-[Ii][Tt][Ee][Mm]${rest}-[Rr][Ee][Cc][Uu][Rr][Ss][Ee]" "recursive deletion is not allowed"
}

# $text: the Git commands that act on the branch of the project.
check_branch() {
  local writes moves pr_merge pulled current head save_line alone=''
  ((work == 1)) && alone=${text%;}
  regex_escape "$main"
  local main_pattern=$REPLY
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
  elif ! [[ $alone =~ ^gh\ pr\ merge\ --merge(\ [[:alnum:]][[:alnum:]._/-]*)?$ ]]; then
    check "${pr_merge}${end}" "a pull request is merged only with 'gh pr merge --merge <number>', alone"
  fi

  # Pulling another branch into the main one is a merge too.
  pulled=''
  if [[ $text =~ git${rest}[[:blank:]]pull([[:blank:]]+-[^[:space:]]+)*[[:blank:]]+[^[:space:]\;\&\|-][^[:space:]\;\&\|]*[[:blank:]]+([^[:space:]\;\&\|\)]+) ]]; then
    pulled=${BASH_REMATCH[2]//[\"\']/}
    [[ $pulled == "$main" || $pulled == [0-9]*\>* || $pulled == \>* || $pulled == -* ]] && pulled=''
  fi
  if [[ -n $pulled ]]; then
    check "${moves}.*git${rest}[[:blank:]]pull${end}" "it merges '$pulled' into '$main'"
  fi

  if [[ $text =~ $writes || -n $pulled ]]; then
    current=''
    if [[ -f $git_dir/HEAD ]]; then
      IFS= read -r head < "$git_dir/HEAD"
      [[ $head == 'ref: refs/heads/'* ]] && current=${head#ref: refs/heads/}
    else
      current=$(git -C "$root" symbolic-ref --quiet --short HEAD 2> /dev/null)
    fi
    save_line='^git merge --no-ff --no-edit [[:alnum:]][[:alnum:]._/-]*$'
    if [[ $current == "$main" && $alone != 'git merge --abort' ]] &&
      ! [[ $mode == result && $alone =~ $save_line ]]; then
      block "the current branch is '$main'; create or switch to a work branch first (in a separate command)"
    fi
  fi
}

for ((i = 0; i < ${#roots[@]}; i++)); do
  root=${roots[i]}
  read_config
  # In its own session a project sees the whole call; in another, only its part.
  if [[ $root == "$session_root" ]]; then
    text=$scan
    reads="$scan $file_path $notebook_path $search_path ${paths[i]}"
  else
    text=${runs[i]}${aims[i]}
    reads="${runs[i]} ${paths[i]}"
  fi
  if [[ -z $plain ]] || ! { hash_only || exact_eval; }; then
    check_protected "$reads"
  fi
  [[ -n $text ]] && check_destructive
  text=${gits[i]}
  [[ -n $text ]] && check_branch
done

exit 0
