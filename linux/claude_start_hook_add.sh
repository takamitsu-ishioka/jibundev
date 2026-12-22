#!/bin/bash
# Claude Code の設定（settings.json）に、会話を始めるときに動かすコマンド（SessionStart フック）を 1 つ足す。もうあれば何も変えない。
# ほかの設定は変えない。最初に書き換える前に、元のファイルを <settings.json>.before_jibundev に残す。
# 設定が JSON として読めなければ、何も変えずに 1 で終わる。ファイルが無ければ作る。
# 中身は claude_hook_add.sh（どのフックにも足せる版）。
set -euo pipefail
BASENAME="$(basename "$0")"
if [ "$#" -ne 2 ] || [ -z "$2" ]; then
  { echo "$BASENAME: Wrong number of arguments"
    echo "usage: $BASENAME <settings.json> <command>"
    echo "example: $BASENAME ~/.claude/settings.json '\"\$HOME/jibundev/constitution/constitution_check.sh\" \"\$HOME/jibundev/constitution\" hook'"
    echo; awk 'NR>1 && /^#/{sub(/^# ?/,""); print; next} NR>1{exit}' "$0"; } >&2
  exit 2
fi
exec "$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)/claude_hook_add.sh" "$1" SessionStart 10 "$2"
