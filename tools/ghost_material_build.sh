#!/bin/bash
# 公開用の Ghost（ghost リポジトリの bin/ghost_public_answer.sh）に渡す資料を、<out_dir> に集める。
# 渡すのは公開済みの文書の原文だけ: 紹介・始め方・作ったひと・利用条件・判例・入門書・論文の最新版（2026-12-21 山田が決定）。
# 論文の最新版を足したのは、入門書と判例が 2026-12-20 の憲法の正本の切り替え（S 式）より前に書かれていて、専門家の質問に答えられなかったため。
# 英語の版は渡さない（正本の言語を特定しない。AI が質問者の言語で答える）。入門書の執筆の計画（book/目次.md）も渡さない。
# <out_dir> は空のフォルダーか、まだ無いフォルダー。前の資料が混ざらないよう、ほかの中身があれば止まる。
# 憲法は渡さない（Ghost は LLint が発行した写しを別に読む）。
# 作者の note 記事のうち、tools/ghost_material_notes.txt に挙げたものも、<out_dir>/note/<guid>.md として渡す。
# 記事は <note_articles_dir>（note-article-manager の articles/）から探す。対話の書き出しの頭にある
# 利用者・日時の行（**User:** など。メールアドレスが入る）は除き、除いた後にメールアドレスが残っていれば止まる。
set -euo pipefail

BASENAME="$(basename "$0")"
REPO_DIR="$(cd "$(dirname "$0")/.." && pwd)"

usage() {
  {
    echo "$BASENAME: $1"
    echo "usage: $BASENAME <note_articles_dir> <out_dir>"
    echo "example: $BASENAME ~/note-article-manager/articles ~/ghost_material"
    echo
    awk 'NR>1 && /^#/{sub(/^# ?/,""); print; next} NR>1{exit}' "$0"
  } >&2
}

if [ "$#" -ne 2 ]; then
  usage "Wrong number of arguments"
  exit 1
fi
notes_dir="$1"
out="$2"
if [ ! -d "$notes_dir" ]; then
  usage "not a directory: $notes_dir"
  exit 1
fi
if [ -e "$out" ] && [ -n "$(ls -A "$out")" ]; then
  echo "$BASENAME: not empty: $out" >&2
  echo "Next: give an empty or new directory (remove the old material first if you mean to replace it)" >&2
  exit 1
fi

cd "$REPO_DIR"
files=(index.md start.md author.md docs/terms.md docs/ghost.md paper/draft.md)
for f in precedents/*.md book/*.md; do
  case "$f" in *.en.md|book/目次.md) continue ;; esac
  files+=("$f")
done

mkdir -p "$out"
n=0; chars=0
for f in "${files[@]}"; do
  mkdir -p "$out/$(dirname "$f")"
  cp "$f" "$out/$f"
  n=$((n + 1)); chars=$((chars + $(wc -m < "$f")))
done
# 作者の note 記事
mkdir -p "$out/note"
while read -r guid; do
  case "$guid" in ''|'#'*) continue ;; esac
  src="$(grep -l -x "guid: \"$guid\"" "$notes_dir"/*/article.md 2>/dev/null | head -1 || true)"
  if [ -z "$src" ]; then
    echo "$BASENAME: note article not found: $guid" >&2
    echo "Next: check tools/ghost_material_notes.txt and $notes_dir" >&2
    exit 1
  fi
  grep -v -E '^\*\*(User|Created|Updated|Exported):\*\*' "$src" > "$out/note/$guid.md"
  if grep -q -E '[A-Za-z0-9._%+-]+@[A-Za-z0-9.-]+\.[A-Za-z]{2,}' "$out/note/$guid.md"; then
    echo "$BASENAME: an email address remains in $guid: stopped" >&2
    echo "Next: remove it from the material before giving it to the Ghost" >&2
    rm -f "$out/note/$guid.md"; exit 1
  fi
  n=$((n + 1)); chars=$((chars + $(wc -m < "$out/note/$guid.md")))
done < "$REPO_DIR/tools/ghost_material_notes.txt"

echo "$BASENAME: copied $n files ($chars chars) from $(git rev-parse --short HEAD) to $out" >&2
echo "Next: give $out to ghost_public_answer.sh as <material_dir>" >&2
