#!/usr/bin/env bash
# 作者の憲法が新しくなった後、その変更を利用者の憲法（_mine/）に 1 行ずつ取り込む。_mine/ が無ければ何もしない。
# 利用者が触っていない行は作者の新しい行にする。利用者だけが変えた行は、そのまま。
# 両方が変えた行は、利用者の行のままにして conflicts.json に書く。どちらにするかは、利用者が constitution_mine_choose.sh で選ぶ。
# 取り込む前の正本は _mine/constitution.before.sexpr に残す。取り込んだ結果が壊れていれば、何も変えずに 1 で終わる。
# exit code: 0 = 取り込んだ・することが無い（選ぶ行が残っていても 0）、1 = 取り込めない、2 = 引数の誤り。
set -euo pipefail
BASENAME="$(basename "$0")"
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd -P)"
if [ "$#" -ne 1 ] || [ ! -f "$1/constitution.sexpr" ]; then
  { echo "$BASENAME: Needs the constitution directory"
    echo "usage: $BASENAME <constitution_dir>"
    echo "example: $BASENAME ~/jibundev/constitution"
    echo; awk 'NR>1 && /^#/{sub(/^# ?/,""); print; next} NR>1{exit}' "$0"; } >&2
  exit 2
fi
M="$1/_mine"
[ -f "$M/constitution.sexpr" ] || [ -f "$M/constitution.tsv" ] || { echo "$BASENAME: no constitution of your own; the author's is used as is. Next: nothing to do" >&2; exit 0; }
# 2026-12-20 より前に作った _mine/ には、S 式の正本が無い。一覧から作る（一覧の中身は変わらない）
# 作るものの形が版で変わることがあるので、正本があるときも、いつも作り直す
"$SCRIPT_DIR/constitution_mine_build.sh" "$1" "$M" || exit 1
W="$(mktemp -d)"; trap 'rm -r -- "$W"' EXIT
X="$SCRIPT_DIR/constitution_source_export.sh"; "$X" tsv < "$1/constitution.sexpr" > "$W/theirs.tsv"
if cmp -s "$M/base.tsv" "$W/theirs.tsv"; then echo "$BASENAME: the author's constitution has not changed. Next: nothing to do" >&2; exit 0; fi
{ echo "input : $1/constitution.sexpr (the author's new constitution)"; echo "output: $M/ (yours)"; } >&2
"$X" tsv < "$M/constitution.sexpr" > "$W/mine.tsv" || { echo "$BASENAME: not taken in, yours is unchanged. Next: fix $M/constitution.sexpr and run this again" >&2; exit 1; }
python3 -I "$SCRIPT_DIR/constitution_mine_merge.py" merge "$M/base.tsv" "$W/mine.tsv" "$W/theirs.tsv" "$M/conflicts.json" "$W" || exit 1
cp "$M/constitution.sexpr" "$W/before"; cat "$1/constitution.accept.jsonl" "$M/accept.jsonl" > "$W/accept"
"$SCRIPT_DIR/constitution_edit.sh" "$M" "$1/constitution.sexpr" my_constitution "$W/accept" < "$W/edits.jsonl" 2> "$W/err" || { echo "$BASENAME: not taken in, yours is unchanged. $(tail -n 1 "$W/err"). Next: fix $M/constitution.sexpr and run this again" >&2; exit 1; }
cp "$W/before" "$M/constitution.before.sexpr"; cp "$W/conflicts.json" "$M/"
cp "$W/theirs.tsv" "$M/base.tsv"   # 最後に書く。途中で止まったら、次にもう一度取り込む
echo "$BASENAME: OK. Next: constitution_check.sh $1 text" >&2
