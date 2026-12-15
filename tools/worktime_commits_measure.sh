#!/bin/bash
# git の commit の時刻から、作業時間の下限を見積もる（論文の「所要時間」用）。
# 対象のリポジトリを stdin から 1 行に 1 つ（REPO_DIR または REPO_DIR:PATH）受け取る。
# GAP 分より近い commit を 1 つの作業のかたまりとし、かたまりごとに最初の commit の前の 10 分を足す。
# ChatGPT との対話や、commit を伴わない思考の時間は含まないので、結果は下限である。
# 出力: 1 行の要約（commits, first, last, elapsed_days, active_days, blocks, gap_minutes, pad_minutes, active_hours_lower）を TSV か JSON で stdout に出す。
set -euo pipefail

BASENAME="$(basename "$0")"
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

usage() {
  {
    echo "$BASENAME: $1"
    echo "usage: $BASENAME <gap_minutes> <tsv|json> < target_list"
    echo "example: printf '%s\n' ~/projects/jibundev ~/projects/platon | $BASENAME 30 tsv"
    echo
    awk 'NR>1 && /^#/{sub(/^# ?/,""); print; next} NR>1{exit}' "$0"
  } >&2
}

if [ "$#" -ne 2 ]; then usage "Wrong number of arguments"; exit 1; fi
case "$1" in ''|*[!0-9]*) usage "gap_minutes must be a positive integer: $1"; exit 1;; esac
case "$2" in tsv|json) ;; *) usage "Format must be tsv or json: $2"; exit 1;; esac
if [ -t 0 ]; then usage "No target list on stdin"; exit 1; fi

if python3 -I "$SCRIPT_DIR/worktime_commits_measure.py" "$1" "$2"; then
  echo "$BASENAME: OK. Next: state the gap and that this is a lower bound when you quote the hours" >&2
else
  echo "$BASENAME: Failed. Next: check that every line on stdin is a git repository (optionally :path)" >&2
  exit 1
fi
