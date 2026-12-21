#!/bin/bash
# 憲法を眺める画面（LLint の llint_view.sh が作る 1 枚の HTML）を、公開サイトの explorer/constitution.html に置く。
# 公開用の Ghost（ghost.html）は、答えにこのページへのリンクがあれば、問答の中に埋め込んで見せる。
# 置くのは作者の憲法（constitution/constitution.tsv）。見るだけの画面で、署名や書き換えはできない。
# 生成物だが、GitHub Pages で配るために git に入れる（intro/ と同じ扱い）。憲法を変えたら作り直す。
# <orig|lang> が言語コードなら、原文の下に訳を並べた写しを explorer/constitution.<lang>.html に置く（英語の表示の Ghost が埋め込む）。
# 訳は表示だけ、という決定の例外: 公開サイトの訪問者は自分の AI で訳せないので、表示の写しとして置く。正本には入れない。
set -euo pipefail

BASENAME="$(basename "$0")"
REPO_DIR="$(cd "$(dirname "$0")/.." && pwd)"

usage() {
  {
    echo "$BASENAME: $1"
    echo "usage: $BASENAME <llint_bin_dir> <orig|lang>"
    echo "example: $BASENAME ~/llint/bin orig"
    echo "example: $BASENAME ~/llint/bin en"
    echo
    awk 'NR>1 && /^#/{sub(/^# ?/,""); print; next} NR>1{exit}' "$0"
  } >&2
}

if [ "$#" -ne 2 ] || ! [[ "$2" =~ ^(orig|[a-z]{2}(-[A-Z]{2})?)$ ]]; then
  usage "Wrong number of arguments"
  exit 1
fi
view="$1/llint_view.sh"
if [ ! -x "$view" ]; then
  usage "not executable: $view"
  exit 1
fi
if [ "$2" = orig ]; then out="$REPO_DIR/explorer/constitution.html"; else out="$REPO_DIR/explorer/constitution.$2.html"; fi
mkdir -p "$(dirname "$out")"
# constitution_view.sh と同じ組み立て（作者の憲法と、作者の署名だけを使う）
tr() { if [ "$1" = orig ]; then cat; else "$REPO_DIR/constitution/constitution_translate.sh" "$1"; fi; }
"$REPO_DIR/constitution/constitution_review_input.sh" < "$REPO_DIR/constitution/constitution.tsv" 2>/dev/null \
  | tr "$2" | "$view" "$REPO_DIR/constitution/constitution.accept.jsonl" > "$out"
echo "$BASENAME: wrote $out ($(wc -c < "$out") bytes)" >&2
echo "$BASENAME: Next: commit explorer/constitution.html and push to publish it" >&2
