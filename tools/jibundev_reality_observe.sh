#!/bin/bash
# jibundev・llint・platon・ghost のリポジトリを読み、JibunDev の現実を観測して JSON Lines で stdout に出す。
# 理想（ideal.jsonl）は読まない。理想に書かれていないことも見つけるため。
set -euo pipefail

BASENAME="$(basename "$0")"
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

usage() {
  {
    echo "$BASENAME: $1"
    echo "usage: $BASENAME <projects_dir> <ghost_repo>"
    echo "example: $BASENAME ~/projects ~/ghost >> jibundev_model/_observations.jsonl"
    echo
    awk 'NR>1 && /^#/{sub(/^# ?/,""); print; next} NR>1{exit}' "$0"
  } >&2
}

if [ "$#" -ne 2 ]; then usage "Wrong number of arguments"; exit 1; fi
for d in "$1/jibundev" "$1/llint" "$1/platon" "$2"; do [ -d "$d" ] || { usage "Not a directory: $d"; exit 1; }; done
exec python3 "$SCRIPT_DIR/jibundev_reality_observe.py" "$@"
