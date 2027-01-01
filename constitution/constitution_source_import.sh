#!/usr/bin/env bash
# 正本がまだ無い憲法（2026-12-20 より前に作った _mine/）の一覧（TSV、stdin）を、S 式の正本の形にして stdout に出す。正本があるときは使わない（直すのは constitution_edit.sh）。LLM は使わない。形の定義は constitution_source.py の先頭。
# <trees.tsv>（文<TAB>木）に木がある文は木で、無い文は切らないまま書く。書いたものを読み戻し、元の一覧と同じでなければ止まる。
set -euo pipefail
BASENAME="$(basename "$0")"
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd -P)"
if [ "$#" -ne 1 ] || [ ! -r "${1:-}" ] || [ -t 0 ]; then
  { echo "$BASENAME: Needs a list of trees, and stdin"
    echo "usage: $BASENAME <trees.tsv> < constitution.tsv > constitution.sexpr"
    echo "example: $BASENAME trees.tsv < constitution/constitution.tsv > constitution.sexpr"
    echo; awk 'NR>1 && /^#/{sub(/^# ?/,""); print; next} NR>1{exit}' "$0"; } >&2
  exit 2
fi
exec python3 -I "$SCRIPT_DIR/constitution_source.py" import "$1"
