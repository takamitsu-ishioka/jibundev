#!/usr/bin/env bash
# 今 AI が読んでいる憲法（利用者の憲法 _mine/ があればそちら、無ければ作者の憲法）を、眺めるための画面をブラウザーで開く。
# 見るだけで、何も変わらない。画面は LLint の llint_view.sh が作る 1 枚の HTML で、_review/view.html に置く（毎回作り直す）。
# chrome.sh か、JibunDev の browser.sh で開く。どちらも無ければ、HTML の場所だけを知らせる。
set -euo pipefail
BASENAME="$(basename "$0")"
DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
if [ "$#" -ne 1 ] || [ ! -x "$1/llint_view.sh" ]; then
  { echo "$BASENAME: Needs the bin directory of LLint"
    echo "usage: $BASENAME <llint_bin_dir>"
    echo "example: $BASENAME ~/llint/bin"
    echo; awk 'NR>1 && /^#/{sub(/^# ?/,""); print; next} NR>1{exit}' "$0"; } >&2
  exit 2
fi
W="$DIR/_review"; mkdir -p "$W"
TSV="$DIR/constitution.tsv"; cat "$DIR/constitution.accept.jsonl" > "$W/accept.view.jsonl"
if [ -f "$DIR/_mine/constitution.tsv" ]; then TSV="$DIR/_mine/constitution.tsv"; cat "$DIR/_mine/accept.jsonl" >> "$W/accept.view.jsonl"; fi
echo "input : $TSV" >&2; echo "output: $W/view.html" >&2
"$DIR/constitution_review_input.sh" < "$TSV" 2>/dev/null | "$1/llint_view.sh" "$W/accept.view.jsonl" > "$W/view.html"
for o in chrome.sh browser.sh; do
  if command -v "$o" >/dev/null; then "$o" "$W/view.html" >&2; echo "$BASENAME: OK. Next: look at the browser" >&2; exit 0; fi
done
echo "$BASENAME: OK. Next: open $W/view.html in a browser" >&2
