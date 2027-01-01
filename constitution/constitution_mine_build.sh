#!/usr/bin/env bash
# 利用者の正本（<mine_dir>/constitution.sexpr）から、利用者の一覧・CLAUDE.md・.wm を全部作り直す。直すのは正本（constitution_edit.sh）。
# 正本がまだ無ければ（2026-12-20 より前に作った _mine/）、一覧から 1 度だけ作る。一覧から正本を作るのは、このときだけ。
# 正本が壊れていれば、何も変えずに 1 で終わる。署名は、作者のものの後に利用者のもの（<mine_dir>/accept.jsonl）を並べて見る（後が勝つ）。
set -euo pipefail
BASENAME="$(basename "$0")"
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd -P)"
if [ "$#" -ne 2 ] || { [ ! -f "${2:-}/constitution.sexpr" ] && [ ! -f "${2:-}/constitution.tsv" ]; }; then
  { echo "$BASENAME: Needs the constitution directory and the directory of your own constitution"
    echo "usage: $BASENAME <constitution_dir> <mine_dir>"
    echo "example: $BASENAME ~/jibundev/constitution ~/jibundev/constitution/_mine"
    echo; awk 'NR>1 && /^#/{sub(/^# ?/,""); print; next} NR>1{exit}' "$0"; } >&2
  exit 2
fi
W="$(mktemp -d)"; trap 'rm -r -- "$W"' EXIT
cat "$1/constitution.accept.jsonl" "$2/accept.jsonl" > "$W/accept"
if [ ! -f "$2/constitution.sexpr" ]; then
  "$SCRIPT_DIR/constitution_source_export.sh" tree < "$1/constitution.sexpr" > "$W/trees"
  "$SCRIPT_DIR/constitution_source_import.sh" "$W/trees" < "$2/constitution.tsv" > "$W/first" 2> "$W/err" \
    || { echo "$BASENAME: nothing was rebuilt: $(tail -n 1 "$W/err")" >&2; exit 1; }
  cat "$W/first" > "$2/constitution.sexpr"
fi
"$SCRIPT_DIR/constitution_build.sh" "$2" my_constitution "$W/accept" 2> "$W/err" \
  || { echo "$BASENAME: nothing was rebuilt: $(tail -n 1 "$W/err")" >&2; exit 1; }
grep "hand edit" "$W/err" >&2 || true
echo "$BASENAME: rebuilt $2/CLAUDE.md. Next: constitution_check.sh $1 text" >&2
