rbc=$(printf '\xe2\x95\x8d')
rbk() {
  local d=$PWD
  [[ $d == $HOME* ]] && d="~${d#$HOME}"
  printf '\e]0;%s\a' "$d"
  if [ -n "$rbstarted" ]; then printf '\e[0m\n'; fi
  rbstarted=1
}
case "$PROMPT_COMMAND" in *rbk*) ;; *) PROMPT_COMMAND="rbk${PROMPT_COMMAND:+;$PROMPT_COMMAND}" ;; esac
PS1='\[\e[48;2;119;136;164;38;2;244;242;238m\] $ \[\e[0m\] '
# soft highlight behind the command text only
PS1='\[\e[48;2;119;136;164;38;2;244;242;238m\] $ \[\e[48;2;217;213;205;38;2;46;46;46m\] '
PS0='\e[0m\e[J'
