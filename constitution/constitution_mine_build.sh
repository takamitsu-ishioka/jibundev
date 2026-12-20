#!/usr/bin/env bash
# 利用者の憲法の一覧（<mine_dir>/constitution.tsv）で直したことを、利用者の正本（<mine_dir>/constitution.sexpr）に入れ、CLAUDE.md などを全部作り直す。
# 正本がまだ無ければ（2026-12-20 より前に作った _mine/）、ここで作る。
# 一覧が壊れていれば、何も変えずに 1 で終わる。署名は、作者のものの後に利用者のもの（<mine_dir>/accept.jsonl）を並べて見る（後が勝つ）。
set -euo pipefail
BASENAME="$(basename "$0")"
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd -P)"
if [ "$#" -ne 2 ] || [ ! -f "$2/constitution.tsv" ]; then
  { echo "$BASENAME: Needs the constitution directory and the directory of your list"
    echo "usage: $BASENAME <constitution_dir> <mine_dir>"
    echo "example: $BASENAME ~/jibundev/constitution ~/jibundev/constitution/_mine"
    echo; awk 'NR>1 && /^#/{sub(/^# ?/,""); print; next} NR>1{exit}' "$0"; } >&2
  exit 2
fi
W="$(mktemp -d)"; trap 'rm -r -- "$W"' EXIT
cat "$1/constitution.accept.jsonl" "$2/accept.jsonl" > "$W/accept"
"$SCRIPT_DIR/constitution_list_take.sh" "$2" "$1/constitution.sexpr" my_constitution "$W/accept" 2> "$W/err" \
  || { echo "$BASENAME: nothing was rebuilt: $(tail -n 1 "$W/err")" >&2; exit 1; }
echo "$BASENAME: rebuilt $2/CLAUDE.md. Next: constitution_check.sh $1 text" >&2
