#!/usr/bin/env bash
# 憲法の一覧（<dir>/constitution.tsv）で直したことを、正本（<dir>/constitution.sexpr）に入れ、正本からほかの形を全部作り直す。LLM は使わない。
# 理由として引かれている文も、番号をたどって一緒に直る。文が変わっていない行は、語の木をそのまま使う（<trees.sexpr> と、今の正本から取る）。
# 一覧が壊れていれば、何も変えずに 1 で終わる。正本の方が新しく、一覧と違うときも、どちらを採るか分からないので止まる。
set -euo pipefail
BASENAME="$(basename "$0")"
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd -P)"
if [ "$#" -ne 4 ] || [ ! -f "${1:-}/constitution.tsv" ] || [ ! -r "${2:-}" ] || [ ! -r "${4:-}" ]; then
  { echo "$BASENAME: Needs a directory with constitution.tsv, an S-expression file to take trees from, a name, and the record of signatures"
    echo "usage: $BASENAME <dir> <trees.sexpr> <name> <accept.jsonl>"
    echo "example: $BASENAME constitution constitution/constitution.sexpr jibundev_constitution constitution/constitution.accept.jsonl"
    echo; awk 'NR>1 && /^#/{sub(/^# ?/,""); print; next} NR>1{exit}' "$0"; } >&2
  exit 2
fi
W="$(mktemp -d)"; trap 'rm -r -- "$W"' EXIT
X="$SCRIPT_DIR/constitution_source_export.sh"; now="$1/constitution.sexpr"
if [ "$now" -nt "$1/constitution.tsv" ] && ! "$X" tsv < "$now" 2>/dev/null | cmp -s - "$1/constitution.tsv"; then
  echo "$BASENAME: $now is newer than the list, and they differ; nothing was changed. Next: constitution_build.sh to use the S-expressions, or touch the list to use the list" >&2; exit 1
fi
{ "$X" tree < "$2"; [ ! -f "$now" ] || "$X" tree < "$now"; } > "$W/trees" 2>/dev/null || true   # 木が取れなくても、切っていない文として書ける
mkdir "$W/new"
"$SCRIPT_DIR/constitution_source_import.sh" "$W/trees" < "$1/constitution.tsv" > "$W/new/constitution.sexpr" 2> "$W/err" \
  && "$SCRIPT_DIR/constitution_build.sh" "$W/new" "$3" "$4" 2> "$W/err" \
  || { echo "$BASENAME: the list is broken; nothing was changed: $(tail -n 1 "$W/err")" >&2; exit 1; }
for f in constitution.sexpr constitution.tsv CLAUDE.md constitution.wm.jsonl; do cat "$W/new/$f" > "$1/$f"; done   # 一覧は正本の後に書く（上の新しさの比べ方のため）
head -n 1 "$W/err" >&2
echo "$BASENAME: OK, $now and what is made from it are up to date. Next: $SCRIPT_DIR/constitution_check.sh $SCRIPT_DIR text" >&2
