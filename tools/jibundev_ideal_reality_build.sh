#!/bin/bash
# 現実を観測して記録に足し、理想と現実のページ（ideal_reality/_index.html）を作り直す。下の 2 つをつなぐだけの手順。
#   jibundev_reality_observe.sh → jibundev_ideal_reality_render.sh
# 観測の記録は追記だけで、前の記録は消さない。
set -euo pipefail

BASENAME="$(basename "$0")"
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

usage() {
  {
    echo "$BASENAME: $1"
    echo "usage: $BASENAME <projects_dir> <ghost_repo>"
    echo "example: $BASENAME ~/projects ~/ghost"
    echo
    awk 'NR>1 && /^#/{sub(/^# ?/,""); print; next} NR>1{exit}' "$0"
  } >&2
}

if [ "$#" -ne 2 ]; then usage "Wrong number of arguments"; exit 1; fi
DIR="$SCRIPT_DIR/../ideal_reality"
{
  echo "$BASENAME: reads:    $1/{jibundev,llint,platon,takamitsu-ishioka.github.io} $2"
  echo "$BASENAME: appends:  ideal_reality/_observations.jsonl"
  echo "$BASENAME: replaces: ideal_reality/_index.html"
} >&2
observed="$("$SCRIPT_DIR/jibundev_reality_observe.sh" "$1" "$2")"
printf "%s\n" "$observed" >> "$DIR/_observations.jsonl"
page="$("$SCRIPT_DIR/jibundev_ideal_reality_render.sh" "$DIR/ideal.jsonl" "$DIR/_observations.jsonl" "$1" html)"
printf "%s\n" "$page" > "$DIR/_index.html"
echo "$BASENAME: OK. Next: chrome.sh $(realpath "$DIR/_index.html")" >&2
