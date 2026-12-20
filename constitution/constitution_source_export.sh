#!/usr/bin/env bash
# S 式の正本（stdin）から、ほかの部品に渡す形を作って stdout に出す。LLM は使わない。
# <tsv> = 憲法の一覧。<tree> = 文と語の木の対応。<uncut> = まだ語に切っていない文（1 行 1 文）。
# 前提がどの行の命題とも一致しないとき（片方だけ直したとき）は、止まって教える。
set -euo pipefail
BASENAME="$(basename "$0")"
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd -P)"
if [ "$#" -ne 1 ] || { [ "${1:-}" != tsv ] && [ "${1:-}" != tree ] && [ "${1:-}" != uncut ]; } || [ -t 0 ]; then
  { echo "$BASENAME: Needs tsv, tree or uncut, and stdin"
    echo "usage: $BASENAME <tsv|tree|uncut> < constitution.sexpr"
    echo "example: $BASENAME tsv < constitution/constitution.sexpr"
    echo; awk 'NR>1 && /^#/{sub(/^# ?/,""); print; next} NR>1{exit}' "$0"; } >&2
  exit 2
fi
exec python3 -I "$SCRIPT_DIR/constitution_source.py" export "$1"
