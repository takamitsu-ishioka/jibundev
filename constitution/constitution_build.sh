#!/usr/bin/env bash
# 憲法の正本（<dir>/constitution.sexpr）から、ほかの部品に渡す形を全部作り直す。LLM も LLint も使わない。
# 作るもの: constitution.tsv（一覧。表で読むため）、CLAUDE.md（Claude Code が読む）、constitution.wm.jsonl（LLint と Ghost が読む）
# 正本が壊れていれば、何も変えずに 1 で終わる。形の流れは正本からの一方通行で、作ったものを直しても正本には戻らない（2027-01-02、山田喜三郎の決定）。
# 直すのは正本（constitution_edit.sh）。一覧か CLAUDE.md を手で直してあったら、捨てずに _constitution.tsv.edited・_CLAUDE.md.edited に残して知らせる。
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
# 一覧と CLAUDE.md が食い違う = どちらかを手で直した（1 行目は作り方の説明なので比べない）
if [ -f "$1/constitution.tsv" ] && [ -f "$1/CLAUDE.md" ] \
   && ! cmp -s <("$SCRIPT_DIR/constitution_md_build.sh" < "$1/constitution.tsv" 2>/dev/null | tail -n +2) <(tail -n +2 "$1/CLAUDE.md"); then
  for f in "constitution.tsv|tsv" "CLAUDE.md|md"; do
    cmp -s <(tail -n +2 "$1/${f%|*}") <(tail -n +2 "$W/${f#*|}") || { cp "$1/${f%|*}" "$1/_${f%|*}.edited"
      echo "$BASENAME: ${f%|*} did not match; a hand edit is not used, because it is made from constitution.sexpr. Kept in $1/_${f%|*}.edited. Next: make the change with constitution_edit.sh" >&2; }
  done
fi
cat "$W/tsv" > "$1/constitution.tsv"; cat "$W/md" > "$1/CLAUDE.md"; cat "$W/wm" > "$1/constitution.wm.jsonl"
tail -n 1 "$W/err" | sed 's/ Next: .*//' >&2
echo "$BASENAME: rebuilt constitution.tsv, CLAUDE.md and constitution.wm.jsonl in $1. Next: $SCRIPT_DIR/constitution_check.sh $SCRIPT_DIR text" >&2
