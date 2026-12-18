#!/usr/bin/env bash
# 憲法（CLAUDE.md）を命題に書き直した一覧（TSV、stdin）から、LLint の世界モデル（.wm、JSON Lines）を組み立てて stdout に出す。
# 列: id, sec（節）, kind, from（支える命題の id。+ でつなぐと「そろって 1 つの前提」）, text
# kind: fact = 事実。rule = 規則。「目的に適うには X が要る」(requires) にする。permit = 許可。LLint に型が無いので .wm に入れず、stderr に出す
# 書き直し（命題への分け方）は AI の案。署名者は空欄のまま出す。正本は CLAUDE.md。
set -euo pipefail
BASENAME="$(basename "$0")"
usage() {
  { echo "$BASENAME: $1"
    echo "usage: $BASENAME <name> < constitution.tsv > constitution.wm.jsonl"
    echo "example: $BASENAME jibundev_constitution < constitution/constitution.tsv > constitution/constitution.wm.jsonl"
    echo; awk 'NR>1 && /^#/{sub(/^# ?/,""); print; next} NR>1{exit}' "$0"; } >&2
}
if [ "$#" -ne 1 ]; then usage "Wrong number of arguments"; exit 1; fi
if [ -t 0 ]; then usage "No input on stdin"; exit 1; fi
exec python3 "$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)/constitution_wm_build.py" "$1"
