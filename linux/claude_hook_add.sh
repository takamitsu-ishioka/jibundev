#!/bin/bash
# Claude Code の設定（settings.json）の <event>（SessionStart・PreCompact・SessionEnd など）に、
# 動かすコマンドを 1 つ足す。同じコマンドがもうあれば何も変えない。
# ほかの設定は変えない。最初に書き換える前に、元のファイルを <settings.json>.before_jibundev に残す。
# 設定が JSON として読めなければ、何も変えずに 1 で終わる。ファイルが無ければ作る。
set -euo pipefail
BASENAME="$(basename "$0")"
if [ "$#" -ne 4 ] || [ -z "$2" ] || [ -z "$4" ] || ! [[ "$3" =~ ^[1-9][0-9]*$ ]]; then
  { echo "$BASENAME: Wrong arguments"
    echo "usage: $BASENAME <settings.json> <event> <timeout_seconds> <command>"
    echo "example: $BASENAME ~/.claude/settings.json PreCompact 60 '\"\$HOME/jibundev/bin/claude_session_save_hook.sh\"'"
    echo; awk 'NR>1 && /^#/{sub(/^# ?/,""); print; next} NR>1{exit}' "$0"; } >&2
  exit 2
fi
{ echo "input : $1"; echo "output: $1 (adds a $2 hook: $4)"; } >&2
exec python3 -I "$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)/claude_hook_add.py" "$1" "$2" "$3" "$4"
