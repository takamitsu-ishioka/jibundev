#!/bin/bash
# Claude Code の会話を Markdown にして、画面（標準出力）に出す。保存するときは > でファイルへ。
# 会話は、会話番号（session ID）か、題名の一部（正規表現。一つだけに当たること）で指定する。
# 「list」を渡すと、会話の一覧（会話番号・更新日時・題名）を出す。
# 書き出した会話には個人情報が入る。保存先は、名前が _ で始まるフォルダー（git の履歴から外す約束）にする。
set -euo pipefail

BASENAME="$(basename "$0")"
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

usage() {
  {
    echo "$BASENAME: $1"
    echo "usage: $BASENAME <session_id>|<title_regex>|list"
    echo "example: $BASENAME list"
    echo "example: $BASENAME 55bfa3fa-0ced-4daf-97ff-92a3b666a5ce > _sessions/2026-12-09_first.md"
    echo "example: $BASENAME '自己紹介' > _sessions/self_intro.md"
    echo
    awk 'NR>1 && /^#/{sub(/^# ?/,""); print; next} NR>1{exit}' "$0"
  } >&2
}

if [ "$#" -ne 1 ]; then
  usage "Expected exactly one argument"
  exit 1
fi
if [[ "$1" == -* ]]; then
  usage "Invalid argument '$1'"
  exit 1
fi

exec python3 -I "$SCRIPT_DIR/claude_session_to_markdown.py" "$1"
