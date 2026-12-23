# groob: a small two-line prompt.
#
#   ╭─ ~/dev/flebop/media/avatars  dev !1              ✘ 1|0 12s  flebop ─╮
#   ╰─$                                                                   ─╯
#
# How it flows:
#
#   you press Enter ─> line-finish   shrink the old prompt to just "$" (transient)
#                   ─> preexec       note the start time
#   command runs
#   command ends    ─> precmd        collect exit code, duration and git status,
#                                    then _groob_render builds the new prompt
#
# Zsh-isms used in here:
#
#   %F{red} / %f      start / stop a colour, inside a prompt string
#   %%                a literal % inside a prompt string
#   ${x:h}  ${x:t}    head / tail of a path (dirname / basename)
#   ${x//a/b}         replace every a with b
#   ${x:-y}           x, or y if x is empty
#   ${x:+y}           y, but only if x is NOT empty
#   $#x               length of a string, or number of items in an array
#   (( ... ))         arithmetic; true when the result is not 0
#   typeset -g        set a global variable from inside a function

# ── Settings ──────────────────────────────────────────────────────────────────

typeset -g GROOB_SLOW_SECONDS=3            # show the duration from this many seconds
typeset -g GROOB_GIT_WAIT=0.05             # wait this long for git, then draw without it
typeset -ga GROOB_ROOT_MARKERS=(.git .venv)  # a folder containing one of these is magenta

typeset -g GROOB_BRANCH_ICON=$'\uf418'     # Nerd Font icons
typeset -g GROOB_VENV_ICON=$'\ue73c'

# ${(%):-%x} is the path of this file, :A makes it absolute.
typeset -g GROOB_GITSTATUS_DIR=${GROOB_GITSTATUS_DIR:-${${(%):-%x}:A:h}/themes/powerlevel10k/gitstatus}

# ── Setup ─────────────────────────────────────────────────────────────────────

zmodload zsh/datetime                      # provides $EPOCHREALTIME
autoload -Uz add-zsh-hook add-zle-hook-widget
setopt prompt_subst                        # expand ${variables} inside PROMPT
export VIRTUAL_ENV_DISABLE_PROMPT=1        # stop venv's activate script editing PROMPT

typeset -g _groob_start= _groob_duration= _groob_git= _groob_git_pwd=
typeset -g _groob_top= _groob_bottom= _groob_short=
typeset -gi _groob_status=0
typeset -ga _groob_pipestatus=(0)

# ── Segments ──────────────────────────────────────────────────────────────────
# Each one puts its text in $REPLY, or leaves it empty to show nothing.
# (Returning through a variable avoids $(...), which starts a slow subprocess.)

# First folder, last folder and project roots are magenta, the rest blue.
# With "short" as argument, blue folders are cut to one letter.
_groob_path() {
  REPLY=
  local shown=${(%):-%~}                   # current directory, with ~ for home
  local -a parts=(${(s:/:)shown})          # split on /
  local dir=$PWD name colour marker
  local -i i

  # Walk from the last folder up to the first; $dir is the real path of parts[i].
  for (( i = $#parts; i >= 1; i-- )); do
    colour=blue
    (( i == 1 || i == $#parts )) && colour=magenta
    for marker in $GROOB_ROOT_MARKERS; do
      [[ -e $dir/$marker ]] && colour=magenta
    done

    name=${(V)parts[i]}                    # (V) makes control characters visible
    [[ $1 == short && $colour == blue ]] && name=${name[1]}
    REPLY="%F{$colour}${name//\%/%%}${REPLY:+%F{blue\}/$REPLY}"
    dir=${dir:h}
  done

  [[ $shown == /* ]] && REPLY="%F{blue}/$REPLY"
}

# Turns the VCS_STATUS_* variables that gitstatus sets into text.
_groob_git_text() {
  REPLY=
  [[ $VCS_STATUS_RESULT == ok-* ]] || return 0   # not in a git repo

  # Branch, else tag, else commit.
  local where=${(V)VCS_STATUS_LOCAL_BRANCH}
  [[ -z $where && -n $VCS_STATUS_TAG ]] && where="#${(V)VCS_STATUS_TAG}"
  [[ -z $where ]] && where="@${VCS_STATUS_COMMIT[1,8]}"
  (( $#where > 32 )) && where[13,-13]=…    # long name: keep both ends
  REPLY="%F{green}$GROOB_BRANCH_ICON ${where//\%/%%}"

  (( VCS_STATUS_COMMITS_BEHIND )) && REPLY+=" %F{green}⇣$VCS_STATUS_COMMITS_BEHIND"
  (( VCS_STATUS_COMMITS_AHEAD  )) && REPLY+=" %F{green}⇡$VCS_STATUS_COMMITS_AHEAD"
  (( VCS_STATUS_STASHES        )) && REPLY+=" %F{green}*$VCS_STATUS_STASHES"
  [[ -n $VCS_STATUS_ACTION     ]] && REPLY+=" %F{red}$VCS_STATUS_ACTION"   # merge, rebase...
  (( VCS_STATUS_NUM_CONFLICTED )) && REPLY+=" %F{red}~$VCS_STATUS_NUM_CONFLICTED"
  (( VCS_STATUS_NUM_STAGED     )) && REPLY+=" %F{yellow}+$VCS_STATUS_NUM_STAGED"
  (( VCS_STATUS_NUM_UNSTAGED   )) && REPLY+=" %F{yellow}!$VCS_STATUS_NUM_UNSTAGED"
  (( VCS_STATUS_NUM_UNTRACKED  )) && REPLY+=" %F{blue}?$VCS_STATUS_NUM_UNTRACKED"
  return 0
}

# Pipelines show every code (✘ 1|0|1), signals show their name (✘ KILL).
# A plain failure shows nothing here: it only turns the $ red.
_groob_exit() {
  REPLY=
  local -a codes=($_groob_pipestatus)
  (( $#codes == 1 && _groob_status <= 128 )) && return 0   # <- delete to show plain codes too
  [[ ${(j::)codes} == *[1-9]* ]] || return 0               # everything succeeded

  # Exit code 128+N means "killed by signal N". $signals starts with EXIT, hence 127.
  local -i i
  for (( i = 1; i <= $#codes; i++ )); do
    (( codes[i] > 128 )) && codes[i]=${signals[codes[i]-127]:-$codes[i]}
  done

  local text=${(j:|:)codes}                # join with |
  (( _groob_status )) && REPLY="%F{red}✘ $text" || REPLY="%F{green}✔ $text"
}

_groob_time() {
  REPLY=
  [[ -n $_groob_duration ]] && (( _groob_duration >= GROOB_SLOW_SECONDS )) || return 0
  local -i s=$(( _groob_duration + 0.5 ))  # -i drops decimals, so +0.5 rounds
  REPLY="$(( s % 60 ))s"
  (( s >= 60    )) && REPLY="$(( s / 60 % 60 ))m $REPLY"
  (( s >= 3600  )) && REPLY="$(( s / 3600 % 24 ))h $REPLY"
  (( s >= 86400 )) && REPLY="$(( s / 86400 ))d $REPLY"
  REPLY="%F{yellow}$REPLY"
}

_groob_venv() {
  REPLY=
  [[ -n $VIRTUAL_ENV ]] || return 0
  local name=${VIRTUAL_ENV:t}
  # A folder called just ".venv" says nothing, so use the project's name.
  [[ $name == (.venv|venv|.env|env) ]] && name=${VIRTUAL_ENV:h:t}
  name=${(V)name}
  REPLY="%F{cyan}$GROOB_VENV_ICON ${name//\%/%%}"
}

# ── Drawing ───────────────────────────────────────────────────────────────────

# Puts the on-screen width of prompt string $1 in $REPLY, ignoring colour codes.
_groob_width() {
  local plain=${1//\%\%/x}                 # %% prints as one character
  plain=${plain//\%F\{[a-z]#\}/}           # drop %F{colour}; [a-z]# is like regex [a-z]*
  REPLY=${(m)#plain}                       # (m) counts columns, so wide characters are 2
}

# Rebuilds the prompt from what precmd collected. Safe to call at any time.
_groob_render() {
  emulate -L zsh -o extended_glob          # known options, only inside this function
  local REPLY segment left right
  local -i room gap

  for segment in _groob_exit _groob_time _groob_venv; do
    $segment
    right+=${REPLY:+$REPLY }               # add it plus a space, unless empty
  done
  right+='%F{white}─╮'

  # Zsh keeps the last column free on line 2, so line 1 must do the same.
  room=$(( COLUMNS - ${ZLE_RPROMPT_INDENT:-1} ))
  _groob_width $right; room=$(( room - REPLY ))

  # Full path first; if that does not fit, the short one.
  local style
  for style in full short; do
    _groob_path $style
    left="%F{white}╭─ $REPLY${_groob_git:+ $_groob_git}"
    _groob_width $left; gap=$(( room - REPLY ))
    (( gap >= 1 )) && break
  done
  # Still does not fit: give up on the right side.
  (( gap >= 1 )) || { right=; gap=0 }

  local char='%F{cyan}$'
  (( _groob_status )) && char='%F{red}$'

  _groob_top="$left${(l:gap:: :)}$right%f"   # (l:gap:: :) makes $gap spaces
  _groob_bottom="%F{white}╰─$char%f "
  _groob_short="$char%f "

  # Single quotes on purpose: PROMPT refers to the variables instead of containing
  # their text. Otherwise prompt_subst would run a branch named '$(rm -rf ~)'.
  PROMPT='${_groob_top}'$'\n''${_groob_bottom}'
  RPROMPT='%F{white}─╯%f'
}

# Makes zsh draw PROMPT again. Only works while you are at the prompt.
_groob_redraw() {
  emulate -L zsh -o prompt_subst
  zle && zle reset-prompt
}

# ── Events ────────────────────────────────────────────────────────────────────

_groob_preexec() { _groob_start=$EPOCHREALTIME }

_groob_precmd() {
  # Must be the first line: every command overwrites these two.
  _groob_status=$? _groob_pipestatus=($pipestatus)
  emulate -L zsh

  # Ctrl-C at the prompt sets $? but leaves $pipestatus from the command before it.
  (( _groob_pipestatus[-1] == _groob_status )) || _groob_pipestatus=($_groob_status)

  _groob_duration=
  [[ -n $_groob_start ]] && _groob_duration=$(( EPOCHREALTIME - _groob_start ))
  _groob_start=                            # so that an empty Enter shows no duration

  # In a new directory the old git text is wrong; otherwise keep it until the update.
  [[ $PWD == $_groob_git_pwd ]] || _groob_git=
  _groob_git_pwd=$PWD

  # If git takes longer than the wait, the result is "tout" and
  # _groob_git_late is called once the answer arrives.
  if (( $+functions[gitstatus_query] )); then
    if ! gitstatus_query -t $GROOB_GIT_WAIT -c _groob_git_late GROOB; then
      _groob_git=
    elif [[ $VCS_STATUS_RESULT != tout ]]; then
      local REPLY
      _groob_git_text; _groob_git=$REPLY
    fi
  fi

  _groob_render
}

_groob_git_late() {
  emulate -L zsh
  local REPLY
  _groob_git_text; _groob_git=$REPLY
  _groob_render
  _groob_redraw
}

# Transient prompt: replace the prompt you just used with a bare $.
_groob_transient() {
  PROMPT='${_groob_short}' RPROMPT=
  _groob_redraw
}

add-zsh-hook preexec _groob_preexec
add-zsh-hook precmd  _groob_precmd
add-zle-hook-widget line-finish _groob_transient

# Ctrl-C skips line-finish, so shrink the prompt here too.
# Returning 128+signal tells zsh to carry on with the normal interrupt.
TRAPINT() {
  zle && _groob_transient && zle -R        # -R: draw now, while the typed text still exists
  return $(( 128 + $1 ))
}

# Terminal resized: the gap between left and right changes.
TRAPWINCH() {
  zle && { _groob_render; _groob_redraw }
}

# ── gitstatus ─────────────────────────────────────────────────────────────────
# A background program that answers "what is the git status?" much faster than git.
# The first start downloads it to ~/.cache/gitstatus. -1 means "count without limit".

if [[ -r $GROOB_GITSTATUS_DIR/gitstatus.plugin.zsh ]]; then
  source $GROOB_GITSTATUS_DIR/gitstatus.plugin.zsh
  gitstatus_stop GROOB && gitstatus_start -s -1 -u -1 -c -1 -d -1 GROOB
else
  print -u2 "groob: no gitstatus in $GROOB_GITSTATUS_DIR, git info is off"
fi
