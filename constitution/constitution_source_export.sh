#!/usr/bin/env bash
# S 式の正本（stdin）から、ほかの部品に渡す形を作って stdout に出す。LLM は使わない。
# <tsv> は憲法の一覧（CLAUDE.md・JSON Lines・画面を作る道具が読む）。<tree> は文と語の木の対応（S 式の .wm を作る道具が読む）。
# 前提がどの行の命題とも一致しないとき（片方だけ直したとき）は、止まって教える。
set -euo pipefail
BASENAME="$(basename "$0")"
if [ "$#" -ne 2 ] || [ ! -f "${1:-}/llint_sexpr.py" ] || { [ "${2:-}" != tsv ] && [ "${2:-}" != tree ]; } || [ -t 0 ]; then
  { echo "$BASENAME: Needs the bin directory of LLint, tsv or tree, and stdin"
    echo "usage: $BASENAME <llint_bin_dir> <tsv|tree> < constitution.sexpr"
    echo "example: $BASENAME ~/projects/llint/bin tsv < constitution/constitution.sexpr > constitution/constitution.tsv"
    echo; awk 'NR>1 && /^#/{sub(/^# ?/,""); print; next} NR>1{exit}' "$0"; } >&2
  exit 2
fi
exec python3 "$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)/constitution_source.py" export "$1" "$2"
