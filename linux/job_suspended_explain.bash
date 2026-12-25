# When a program is suspended (Ctrl+Z), say what just happened and how to bring it back, right there.
# Sourced from ~/.bashrc (the block between the jibundev markers). Ctrl+Z itself is left as it is: it is a way in to UNIX.
__jibundev_told=
__jibundev_explain_suspended() {
  local status=$? number='\#' job what="The program" kept="" ; number="${number@P}"
  # 148 = 128 + SIGTSTP (Ctrl+Z), 147 = 128 + SIGSTOP (a program that suspends itself). Enter on an empty line keeps the status: say it once.
  if [[ $status == 14[78] && $number != "$__jibundev_told" ]]; then
    __jibundev_told=$number; job="$(jobs -s %+ 2>/dev/null)"
    if [ -n "$job" ]; then
      case "$job" in *claude*) what="Claude Code"; kept=" Your conversation is still there." ;; esac
      printf '%s\n' "" "What just happened?" \
        "  You pressed Ctrl+Z. On Linux it does not mean \"undo\". It means \"pause this program and give me the terminal\"." \
        "  $what is paused, not closed and not broken.$kept" \
        "Next: type  fg  and press Enter to go back to it. (fg = foreground)"
    fi
  fi
  return "$status"
}
case ";${PROMPT_COMMAND[*]-};" in *__jibundev_explain_suspended*) ;; *)
  PROMPT_COMMAND="__jibundev_explain_suspended${PROMPT_COMMAND:+;$PROMPT_COMMAND}" ;; esac  # first, while $? is still the program's
