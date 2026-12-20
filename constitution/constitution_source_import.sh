#!/usr/bin/env bash
# 憲法の一覧（TSV、stdin）を、S 式の正本の形にして stdout に出す。LLM は使わない。形の定義は constitution_source.py の先頭。
# <trees.tsv>（文<TAB>木）に木がある文は木で、無い文は切らないまま 1 つの語として書く。
set -euo pipefail
BASENAME="$(basename "$0")"
if [ "$#" -ne 2 ] || [ ! -f "${1:-}/llint_sexpr.py" ] || [ ! -r "${2:-}" ] || [ -t 0 ]; then
  { echo "$BASENAME: Needs the bin directory of LLint, a list of trees, and stdin"
    echo "usage: $BASENAME <llint_bin_dir> <trees.tsv> < constitution.tsv > constitution.sexpr"
    echo "example: $BASENAME ~/projects/llint/bin constitution/constitution.tree.tsv < constitution/constitution.tsv > constitution/constitution.sexpr"
    echo; awk 'NR>1 && /^#/{sub(/^# ?/,""); print; next} NR>1{exit}' "$0"; } >&2
  exit 2
fi
exec python3 "$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)/constitution_source.py" import "$1" "$2"
