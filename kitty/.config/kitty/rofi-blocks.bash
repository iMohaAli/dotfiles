rbc=$(printf '\xe2\x95\x8d')
rbk() {
  local d=$PWD
  [[ $d == $HOME* ]] && d="~${d#$HOME}"
  printf '\e]0;%s\a' "$d"
  if [ -n "$rbstarted" ]; then
    local l; printf -v l '%*s' "$COLUMNS" ''
    printf '\e[0m\e[38;2;119;136;164m%s\e[0m\n\n' "${l// /$rbc}"
  fi
  rbstarted=1
}
case "$PROMPT_COMMAND" in *rbk*) ;; *) PROMPT_COMMAND="rbk${PROMPT_COMMAND:+;$PROMPT_COMMAND}" ;; esac
PS1='\[\e[48;2;119;136;164;38;2;244;242;238m\] $ \[\e[K\]'
PS0='\e[0m'
