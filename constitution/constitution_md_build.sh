#!/usr/bin/env bash
# 憲法の一覧（constitution.tsv、stdin）から、Claude Code が読む CLAUDE.md を作って stdout に出す。
# Claude が読む文と LLint が調べる文（.wm）を同じにするため、命題の文をそのまま並べる（2026-12-18、山田喜三郎の決定）。
# kind: md = そのまま書く行（見出し・読み込みの行など）。rule・fact・permit = 箇条書きの 1 行。example = 直前の行の下の「例: 」。
# see 列があれば「（判例: <see>）」を添える。署名は見ない（署名の確かめは .wm を組み立てる constitution_wm_build.sh が行う）。
set -euo pipefail
BASENAME="$(basename "$0")"
usage() {
  { echo "$BASENAME: $1"
    echo "usage: $BASENAME < constitution.tsv > CLAUDE.md"
    echo "example: $BASENAME < constitution/constitution.tsv > constitution/CLAUDE.md"
    echo; awk 'NR>1 && /^#/{sub(/^# ?/,""); print; next} NR>1{exit}' "$0"; } >&2
}
if [ "$#" -ne 0 ]; then usage "Wrong number of arguments"; exit 1; fi
if [ -t 0 ]; then usage "No input on stdin"; exit 1; fi
exec python3 "$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)/constitution_md_build.py"
