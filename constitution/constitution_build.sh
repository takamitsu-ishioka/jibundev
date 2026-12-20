#!/usr/bin/env bash
# 憲法の正本（<dir>/constitution.sexpr）から、ほかの部品に渡す形を全部作り直す。LLM も LLint も使わない。
# 作るもの: constitution.tsv（一覧。直すとき・画面・更新が使う）、CLAUDE.md（Claude Code が読む）、constitution.wm.jsonl（LLint と Ghost が読む）
# 正本が壊れていれば、何も変えずに 1 で終わる。一覧の方を直したときは、こちらではなく constitution_list_take.sh を使う。
set -euo pipefail
BASENAME="$(basename "$0")"
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd -P)"
if [ "$#" -ne 3 ] || [ ! -f "${1:-}/constitution.sexpr" ] || [ ! -r "${3:-}" ]; then
  { echo "$BASENAME: Needs a directory with constitution.sexpr, a name, and the record of signatures"
    echo "usage: $BASENAME <dir> <name> <accept.jsonl>"
    echo "example: $BASENAME constitution jibundev_constitution constitution/constitution.accept.jsonl"
    echo; awk 'NR>1 && /^#/{sub(/^# ?/,""); print; next} NR>1{exit}' "$0"; } >&2
  exit 2
fi
W="$(mktemp -d)"; trap 'rm -r -- "$W"' EXIT
"$SCRIPT_DIR/constitution_source_export.sh" tsv < "$1/constitution.sexpr" > "$W/tsv" 2> "$W/err" \
  && "$SCRIPT_DIR/constitution_md_build.sh" < "$W/tsv" > "$W/md" 2> "$W/err" \
  && "$SCRIPT_DIR/constitution_wm_build.sh" "$2" "$3" < "$W/tsv" > "$W/wm" 2> "$W/err" \
  || { echo "$BASENAME: the constitution is broken; nothing was rebuilt: $(tail -n 1 "$W/err")" >&2; exit 1; }
cat "$W/tsv" > "$1/constitution.tsv"; cat "$W/md" > "$1/CLAUDE.md"; cat "$W/wm" > "$1/constitution.wm.jsonl"
tail -n 1 "$W/err" | sed 's/ Next: .*//' >&2
echo "$BASENAME: rebuilt constitution.tsv, CLAUDE.md and constitution.wm.jsonl in $1. Next: $SCRIPT_DIR/constitution_check.sh $SCRIPT_DIR text" >&2
