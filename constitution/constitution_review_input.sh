#!/usr/bin/env bash
# 憲法の一覧（constitution.tsv、stdin）を、LLint の命題を読む画面（llint_review.sh）が読む JSON にして stdout に出す。
# 節は見出し（## の行）、命題は rule・fact・permit の行、「支える理由」は from の列から作る。何も変えない。
set -euo pipefail
BASENAME="$(basename "$0")"
if [ "$#" -ne 0 ] || [ -t 0 ]; then
  { echo "$BASENAME: Wrong number of arguments, or no stdin"
    echo "usage: $BASENAME < constitution.tsv > constitution.review.json"
    echo "example: $BASENAME < constitution/constitution.tsv"
    echo; awk 'NR>1 && /^#/{sub(/^# ?/,""); print; next} NR>1{exit}' "$0"; } >&2
  exit 1
fi
exec python3 "$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)/constitution_review_input.py"
