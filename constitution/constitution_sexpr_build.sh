#!/usr/bin/env bash
# 憲法の世界モデル（constitution.wm.jsonl）を、S 式（constitution.wm）にする。C++ の芯が cons セルとして読む形。
# 文を語の木に切るところだけ LLM（claude -p）がする。切った木は constitution.tree.tsv（文<TAB>木）に残し、文が変わった行だけ切り直す。
# 書く前に確かめること: (1) 木を読み戻すと、元の文と 1 文字も違わない (2) S 式と JSON Lines の中身が同じ (3) C++ の芯で読んで書き戻すと、1 バイトも違わない
# 署名はヒトが認めた文に対するもの。文は 1 文字も変わらないので引き継ぐが、木（語の切り方）は AI の案で、ヒトは認めていない。
# 終了コード: 0 = できた、1 = 確かめで違いが出た・LLM が切れなかった（憲法のファイルは変えない）、2 = 引数の誤り・道具が無い
set -euo pipefail
BASENAME="$(basename "$0")"
if [ "$#" -ne 3 ] || [ ! -f "${2:-}/constitution.wm.jsonl" ]; then
  { echo "$BASENAME: Needs the bin directory of LLint, a directory with constitution.wm.jsonl, and a model"
    echo "usage: $BASENAME <llint_bin_dir> <constitution_dir> <model>"
    echo "example: $BASENAME ~/projects/llint/bin constitution opus"
    echo; awk 'NR>1 && /^#/{sub(/^# ?/,""); print; next} NR>1{exit}' "$0"; } >&2
  exit 2
fi
LL="$1"; D="$2"
[ -x "$LL/llint_wm_sexpr.sh" ] && [ -x "$1/../_build/llint_sexpr_canon" ] || { echo "$BASENAME: LLint is not ready in $1. Next: update it and run its initialize.sh" >&2; exit 2; }
W="$(mktemp -d)"; trap 'rm -r -- "$W"' EXIT
echo "input : $D/constitution.wm.jsonl, $D/constitution.tree.tsv (if any)" >&2
echo "output: $D/constitution.tree.tsv, $D/constitution.wm" >&2
fail() { echo "$BASENAME: $1. Nothing was changed. Next: $2" >&2; exit 1; }
touch "$W/old"; [ ! -f "$D/constitution.tree.tsv" ] || cat "$D/constitution.tree.tsv" > "$W/old"
python3 -c 'import json,sys
for l in sys.stdin:
    r = json.loads(l)
    if r["kind"] == "prop": print(r["text"])' < "$D/constitution.wm.jsonl" > "$W/texts"
awk -F'\t' 'NR==FNR{have[$1]=1; next} !($0 in have)' "$W/old" "$W/texts" > "$W/todo"
echo "$BASENAME: $(wc -l < "$W/todo") of $(wc -l < "$W/texts") sentences need a tree" >&2
touch "$W/new"
[ ! -s "$W/todo" ] || "$LL/llint_prop_tree.sh" "$3" < "$W/todo" > "$W/new" || fail "some sentences could not be cut" "run it again"
# 憲法の順に並べる。憲法から消えた文の木は落ちる
awk -F'\t' 'FILENAME!=ARGV[ARGC-1]{t[$1]=$0; next} $0 in t{print t[$0]}' "$W/old" "$W/new" "$W/texts" > "$W/trees"
"$LL/llint_wm_sexpr.sh" "$W/trees" < "$D/constitution.wm.jsonl" > "$W/constitution.wm" 2> "$W/err" || { cat "$W/err" >&2; fail "could not build the S-expressions" "read the line above"; }
"$LL/llint_wm_same.sh" "$D/constitution.wm.jsonl" "$W/constitution.wm" >&2 || fail "the two forms differ" "read the lines above"
"$LL/llint_sexpr_canon.sh" < "$W/constitution.wm" > "$W/canon" || fail "the C++ core cannot read it" "read the line above"
cmp -s "$W/constitution.wm" "$W/canon" || fail "the C++ core writes it back differently" "compare with llint_sexpr_canon.sh"
cat "$W/trees" > "$D/constitution.tree.tsv"; cat "$W/constitution.wm" > "$D/constitution.wm"
echo "$BASENAME: OK. Next: look at git diff, then commit" >&2
