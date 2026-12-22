#!/bin/bash
# Claude Code のフック（PreCompact = 会話を詰め直す直前、SessionEnd = 会話を閉じるとき）
# から呼ばれ、その会話の対話ログの原本を claude_session_save.sh で ~/_dialogue_log/ に保存する。
# AI が会話の途中を忘れる前と、会話を閉じたときに、一言残らず書き残す。
# フックの入力（JSON）は stdin。claude -p から作られた会話は保存しない。
# 会話を止めないように、失敗しても終了コードは 0。結果は ~/_dialogue_log/_hook.log に書く。
set -uo pipefail
BASENAME="$(basename "$0")"
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
if [ -t 0 ]; then
  { echo "$BASENAME: Expected the hook input (JSON) on stdin"
    echo "usage: $BASENAME < hook_input.json"
    echo "example: echo '{\"session_id\":\"55bfa3fa-0ced-4daf-97ff-92a3b666a5ce\",\"hook_event_name\":\"PreCompact\"}' | $BASENAME"
    echo; awk 'NR>1 && /^#/{sub(/^# ?/,""); print; next} NR>1{exit}' "$0"; } >&2
  exit 2
fi
log_dir="$HOME/_dialogue_log"; mkdir -p "$log_dir"; log="$log_dir/_hook.log"
session_id="$(python3 "$SCRIPT_DIR/claude_session_save_hook.py" 2>>"$log")"
[ -n "$session_id" ] || exit 0
{ echo "$(date '+%F %T') $session_id"; "$SCRIPT_DIR/claude_session_save.sh" "$session_id"; } >>"$log" 2>&1
exit 0
