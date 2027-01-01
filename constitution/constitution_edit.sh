#!/usr/bin/env bash
# 憲法の正本（<dir>/constitution.sexpr）を直し、正本からほかの形（一覧・CLAUDE.md・.wm）を全部作り直す。憲法を直す操作は、画面も更新も、全部ここを通る。LLM は使わない。
# 直し方は stdin に 1 行 1 つの JSON で書く:
#   {"op":"text","id":"p2","old":"今の文","text":"新しい文"}   文を直す。理由として引かれている所も一緒に直る。old は省ける（あれば、今の文と同じかを確かめる）
#   {"op":"put","after":"b18","row":{"id":"my_1","sec":"二","kind":"rule","from":"","text":"文","see":""}}   行を足す。同じ id があれば、その場所で置き換える。after が null なら先頭
#   {"op":"rename","id":"a","to":"b"}   {"op":"remove","id":"a"}
# kind は fact・rule・permit・md・example。from は理由の行の id（+ でつなぐ）。
# 文が変わらない行は、語の木をそのまま使う。新しい文の木は <trees.sexpr> にあれば使い、無ければ切らないまま書く（constitution_source_cut.sh で後から切る）。
# 直し方か、直した結果が壊れていれば、何も変えずに 1 で終わる。署名はしない（constitution_review.sh でヒトが認める）。
set -euo pipefail
BASENAME="$(basename "$0")"
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd -P)"
if [ "$#" -ne 4 ] || [ ! -f "${1:-}/constitution.sexpr" ] || [ ! -r "${2:-}" ] || [ ! -r "${4:-}" ] || [ -t 0 ]; then
  { echo "$BASENAME: Needs a directory with constitution.sexpr, an S-expression file to take trees from, a name, the record of signatures, and the edits on stdin"
    echo "usage: $BASENAME <dir> <trees.sexpr> <name> <accept.jsonl> < edits.jsonl"
    echo "example: echo '{\"op\":\"text\",\"id\":\"p2\",\"text\":\"新しい文\"}' | $BASENAME constitution constitution/constitution.sexpr jibundev_constitution constitution/constitution.accept.jsonl"
    echo; awk 'NR>1 && /^#/{sub(/^# ?/,""); print; next} NR>1{exit}' "$0"; } >&2
  exit 2
fi
W="$(mktemp -d)"; trap 'rm -r -- "$W"' EXIT
cat > "$W/edits"; mkdir "$W/new"
"$SCRIPT_DIR/constitution_source_export.sh" tree < "$2" > "$W/trees" 2>/dev/null || true   # 木が取れなくても、切っていない文として書ける
python3 -I "$SCRIPT_DIR/constitution_source.py" edit "$W/edits" "$W/trees" < "$1/constitution.sexpr" > "$W/new/constitution.sexpr" 2> "$W/err" \
  && "$SCRIPT_DIR/constitution_build.sh" "$W/new" "$3" "$4" 2> "$W/err" \
  || { echo "$BASENAME: nothing was changed: $(tail -n 1 "$W/err")" >&2; exit 1; }
cat "$W/new/constitution.sexpr" > "$1/constitution.sexpr"
"$SCRIPT_DIR/constitution_build.sh" "$1" "$3" "$4"
