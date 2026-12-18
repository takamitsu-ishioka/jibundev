#!/usr/bin/env bash
# 憲法（CLAUDE.md）を命題に書き直した一覧（TSV、stdin）から、LLint の世界モデル（.wm、JSON Lines）を組み立てて stdout に出す。
# 列: id, sec（節）, kind, from（支える命題の id。+ でつなぐと「そろって 1 つの前提」）, text, see（判例の名前。CLAUDE.md にだけ出す）
# md（見出しなど）と example（例え）は命題ではないので .wm に入れない。CLAUDE.md は constitution_md_build.sh が同じ一覧から作る
# kind: fact = 事実。rule = 規則。「目的に適うには X が要る」(requires) にする。permit = 許可。LLint に型が無いので .wm に入れず、stderr に出す
# 書き直し（命題への分け方）は AI の案。<signature.tsv> の最後の行の sha256 が一覧（stdin）と一致するときだけ、その行の署名者を入れる。
# 一覧を 1 文字でも変えると署名は外れ、署名し直すまで AI の案に戻る。正本は CLAUDE.md。
set -euo pipefail
BASENAME="$(basename "$0")"
usage() {
  { echo "$BASENAME: $1"
    echo "usage: $BASENAME <name> <signature.tsv> < constitution.tsv > constitution.wm.jsonl"
    echo "example: $BASENAME jibundev_constitution constitution/constitution.signature.tsv < constitution/constitution.tsv > constitution/constitution.wm.jsonl"
    echo; awk 'NR>1 && /^#/{sub(/^# ?/,""); print; next} NR>1{exit}' "$0"; } >&2
}
if [ "$#" -ne 2 ]; then usage "Wrong number of arguments"; exit 1; fi
if [ -t 0 ]; then usage "No input on stdin"; exit 1; fi
if [ ! -r "$2" ]; then usage "Cannot read: $2"; exit 1; fi
exec python3 "$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)/constitution_wm_build.py" "$1" "$2"
