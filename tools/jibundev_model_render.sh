#!/bin/bash
# 理想と、最新の観測（現実）を左右に分けたページ（html）か、突き合わせの表（tsv）を stdout に出す。
# 概念図・木・説明・証拠を、全体から要素へ降りられるページにする。「違う」は、どちらを直すべきかを意味しない。
set -euo pipefail

BASENAME="$(basename "$0")"
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

usage() {
  {
    echo "$BASENAME: $1"
    echo "usage: $BASENAME <ideal.jsonl> <observations.jsonl> <terms.jsonl> <projects_dir> <html|tsv>"
    echo "example: $BASENAME jibundev_model/ideal.jsonl jibundev_model/_observations.jsonl jibundev_model/terms.jsonl ~/projects tsv"
    echo
    awk 'NR>1 && /^#/{sub(/^# ?/,""); print; next} NR>1{exit}' "$0"
  } >&2
}

if [ "$#" -ne 5 ]; then usage "Wrong number of arguments"; exit 1; fi
for f in "$1" "$2" "$3"; do [ -r "$f" ] || { usage "Cannot read: $f"; exit 1; }; done
case "$5" in html|tsv) ;; *) usage "Format must be html or tsv: $5"; exit 1;; esac
PYTHONDONTWRITEBYTECODE=1 exec python3 "$SCRIPT_DIR/jibundev_model_render.py" "$@"
