#!/usr/bin/env bash
# 作者と利用者の両方が変えた行（_mine/conflicts.json）について、2 つの文を LLint の画面（llint_choice_review.sh）に並べ、利用者に選んでもらう。
# 選んだ文は正本 _mine/constitution.sexpr に入り、その行を認めた署名として _mine/accept.jsonl に足す。「あとで」「どれでもない」は、次にまた聞く。
# exit code: 0 = 全部決まった・選ぶ行が無い、1 = 残っている、2 = 誤り。
set -euo pipefail
BASENAME="$(basename "$0")"
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd -P)"
if [ "$#" -ne 4 ] || [ ! -x "$1/llint_choice_review.sh" ] || [ ! -f "$2/_mine/conflicts.json" ]; then
  { echo "$BASENAME: Needs the bin directory of LLint, a constitution directory that has _mine/, your name, and a port"
    echo "usage: $BASENAME <llint_bin_dir> <constitution_dir> <signer> <port>"
    echo "example: $BASENAME ~/llint/bin ~/jibundev/constitution taro 8795"
    echo; awk 'NR>1 && /^#/{sub(/^# ?/,""); print; next} NR>1{exit}' "$0"; } >&2
  exit 2
fi
M="$2/_mine"
{ echo "input : $M/conflicts.json"; echo "output: your choices go into $M/constitution.sexpr and $M/accept.jsonl (signer: $3)"; } >&2
W="$(mktemp -d)"; trap 'rm -r -- "$W"' EXIT
"$SCRIPT_DIR/constitution_source_export.sh" tsv < "$M/constitution.sexpr" > "$W/mine.tsv"
python3 -I "$SCRIPT_DIR/constitution_mine_merge.py" items "$W/mine.tsv" "$M/conflicts.json" > "$W/items.json"
rc=0; "$1/llint_choice_review.sh" "$M/choices.jsonl" "$3" "$4" < "$W/items.json" > "$W/answers.jsonl" || rc=$?
[ "$rc" != 2 ] || exit 2
cp "$M/accept.jsonl" "$W/"
python3 -I "$SCRIPT_DIR/constitution_mine_merge.py" apply "$W/mine.tsv" "$M/conflicts.json" "$W/answers.jsonl" "$W"
cp "$M/constitution.sexpr" "$W/before"; cat "$2/constitution.accept.jsonl" "$W/accept.jsonl" > "$W/accept"
"$SCRIPT_DIR/constitution_edit.sh" "$M" "$2/constitution.sexpr" my_constitution "$W/accept" < "$W/edits.jsonl" 2> "$W/err" || { echo "$BASENAME: your choices make a broken constitution, so nothing was changed. $(tail -n 1 "$W/err"). They are kept in $M/choices.jsonl" >&2; exit 2; }
cp "$W/before" "$M/constitution.before.sexpr"; cp "$W/conflicts.json" "$W/accept.jsonl" "$M/"
if [ "$(cat "$M/conflicts.json")" = '{}' ]; then echo "$BASENAME: OK, all chosen. Next: constitution_check.sh $2 text" >&2
else echo "$BASENAME: some rows are left. Next: run the same command again" >&2; exit 1; fi
