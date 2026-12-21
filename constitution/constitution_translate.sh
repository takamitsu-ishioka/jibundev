#!/bin/bash
# 憲法の命題の一覧（constitution_review_input.sh の出す JSON、stdin）に、<lang> の訳を付けて stdout に出す。
# 訳は表示だけ（2026-12-21 山田: 原文と訳文を常に両方見せる、訳は保存しない）。LLint の画面（llint_view.sh・llint_review.sh）が原文の下に並べる。
# 署名は原文に付くので、訳を付けても認めた・まだの印は変わらない。
# 訳すのは AI（claude -p）。決定論で書けない部分だけを渡し、受け取った訳は、全部の命題がそろっているかをスクリプトが確かめる。
# 規則（rule）は、画面と同じ「目的に適うには、…ことが要る。」の形の文にしてから訳す。
set -euo pipefail
BASENAME="$(basename "$0")"
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
if [ "$#" -ne 1 ] || [ -t 0 ] || ! [[ "$1" =~ ^[a-z]{2}(-[A-Z]{2})?$ ]]; then
  { echo "$BASENAME: Needs one language code and the list on stdin"
    echo "usage: $BASENAME <lang> < constitution.review.json > constitution.review.<lang>.json"
    echo "example: constitution_review_input.sh < constitution.tsv | $BASENAME en | llint_view.sh constitution.accept.jsonl > view.html"
    echo; awk 'NR>1 && /^#/{sub(/^# ?/,""); print; next} NR>1{exit}' "$0"; } >&2
  exit 2
fi
command -v claude >/dev/null || { echo "$BASENAME: claude (Claude Code) is not found" >&2; echo "Next: install Claude Code, or open the screen without translation" >&2; exit 1; }
exec python3 -I "$SCRIPT_DIR/constitution_translate.py" "$1"
