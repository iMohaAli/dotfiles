# No colors while typing, so arrow keys leave no traces.
# The command is highlighted after Enter.
HISTCONTROL=ignoredups
rbk() {
  local d=$PWD
  [[ $d == $HOME* ]] && d="~${d#$HOME}"
  printf '\e]0;%s\a' "$d"
  if [ -n "$rbstarted" ]; then printf '\n'; fi
  rbstarted=1
}
rbp() {
  local h c line rows=0 pad=4
  h=$(HISTTIMEFORMAT= history 1)
  [[ $h =~ ^[[:space:]]*[0-9]+[*]?[[:space:]]+(.*)$ ]]; if [ $? != 0 ]; then return; fi
  c=${BASH_REMATCH[1]}
  while IFS= read -r line; do
    rows=$((rows + (${#line} + pad + COLUMNS - 1) / COLUMNS))
    if [ "$rows" -eq 0 ]; then rows=1; fi
    pad=0
  done <<< "$c"
  if [ "$rows" -ge "$LINES" ]; then return; fi
  printf '\e[%dA\r\e[J\e]133;A\a' "$rows"
  printf '\e[48;2;119;136;164;38;2;244;242;238m $ \e[0m '
  printf '\e[48;2;197;204;217;38;2;46;46;46m%s\e[0m\n\r' "$c"
}
case "$PROMPT_COMMAND" in *rbk*) ;; *) PROMPT_COMMAND="rbk${PROMPT_COMMAND:+;$PROMPT_COMMAND}" ;; esac
PS1='\[\e[48;2;119;136;164;38;2;244;242;238m\] $ \[\e[0m\] '
PS0='$(rbp)'
