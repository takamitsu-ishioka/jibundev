#!/bin/bash
# JibunDev の感想・不具合・要望を作者に送るための、メールの作成画面を開く。
# 下書きは stdin で渡す: 1 行目が件名、2 行目は空行、3 行目以降が本文。
# 送信はしない。宛先・件名・本文を埋めた画面を開くだけで、送信ボタンは利用者が押す。
# mailto は Windows の既定のメールソフトで、gmail はブラウザーの Gmail で開く。
# 個人情報・秘密らしいもの（Windows のユーザー名を含むパス、鍵、パスワード）があれば、開かずに止まる。
# --dry-run を付けると、開かずに URL を表示するだけにする。宛先・件名・本文の長さは、--dry-run でも stderr に出す。
# AI は先に --dry-run で動かし、宛先を含めて利用者に見せてから、許可を得て --dry-run なしで動かす。
set -euo pipefail

BASENAME="$(basename "$0")"
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

usage() {
  {
    echo "$BASENAME: $1"
    echo "usage: $BASENAME <mailto|gmail> [--dry-run] < draft.txt"
    echo "example: printf 'インストールが途中で止まる\n\n3/6 のところで止まりました。\n' | $BASENAME gmail"
    echo "example: $BASENAME mailto --dry-run < _feedback/draft.txt"
    echo
    awk 'NR>1 && /^#/{sub(/^# ?/,""); print; next} NR>1{exit}' "$0"
  } >&2
}

if [ "$#" -lt 1 ] || [ "$#" -gt 2 ]; then
  usage "Wrong number of arguments"
  exit 1
fi
kind="$1"
case "$kind" in
  mailto|gmail) ;;
  *) usage "Unknown kind: $kind"; exit 1 ;;
esac
dry_run=0
if [ "$#" -eq 2 ]; then
  if [ "$2" = "--dry-run" ]; then
    dry_run=1
  else
    usage "Unknown option: $2"
    exit 1
  fi
fi
if [ -t 0 ]; then
  usage "The draft must come from stdin"
  exit 1
fi

url="$(python3 "$SCRIPT_DIR/jibundev_feedback_open.py" "$kind")"

if [ "$dry_run" -eq 1 ]; then
  echo "$url"
  echo "$BASENAME: dry run, nothing was opened. Next: show the user the to, subject and body above, ask for permission, then run again without --dry-run" >&2
  exit 0
fi

"$SCRIPT_DIR/browser.sh" "$url"
echo "$BASENAME: Next: check the recipient, subject and body in the compose screen, then press Send yourself" >&2
