#!/usr/bin/env bash
# 作者の憲法が新しくなった後、その変更を利用者の憲法（_mine/）に 1 行ずつ取り込む。_mine/ が無ければ何もしない。
# 利用者が触っていない行は作者の新しい行にする。利用者だけが変えた行は、そのまま。
# 両方が変えた行は、利用者の行のままにして conflicts.json に書く。どちらにするかは、利用者が constitution_mine_choose.sh で選ぶ。
# 取り込む前の一覧は _mine/constitution.before.tsv に残す。取り込んだ結果が壊れていれば、何も変えずに 1 で終わる。
# exit code: 0 = 取り込んだ・することが無い（選ぶ行が残っていても 0）、1 = 取り込めない、2 = 引数の誤り。
set -euo pipefail
BASENAME="$(basename "$0")"
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd -P)"
if [ "$#" -ne 1 ] || [ ! -f "$1/constitution.tsv" ]; then
  { echo "$BASENAME: Needs the constitution directory"
    echo "usage: $BASENAME <constitution_dir>"
    echo "example: $BASENAME ~/jibundev/constitution"
    echo; awk 'NR>1 && /^#/{sub(/^# ?/,""); print; next} NR>1{exit}' "$0"; } >&2
  exit 2
fi
M="$1/_mine"
[ -f "$M/constitution.tsv" ] || { echo "$BASENAME: no list of your own; the author's is used as is. Next: nothing to do" >&2; exit 0; }
# 2026-12-20 より前に作った _mine/ には、S 式の正本が無い。一覧から作る（一覧の中身は変わらない）
[ -f "$M/constitution.sexpr" ] || "$SCRIPT_DIR/constitution_mine_build.sh" "$1" "$M" || echo "$BASENAME: your constitution has no S-expressions yet; it still works as before" >&2
if cmp -s "$M/base.tsv" "$1/constitution.tsv"; then echo "$BASENAME: the author's list has not changed. Next: nothing to do" >&2; exit 0; fi
{ echo "input : $1/constitution.tsv (the author's new list)"; echo "output: $M/ (your list)"; } >&2
W="$(mktemp -d)"; trap 'rm -r -- "$W"' EXIT
cp "$M/accept.jsonl" "$W/"; [ ! -f "$M/constitution.sexpr" ] || cp "$M/constitution.sexpr" "$W/"   # 正本は、語の木を引き継ぐため
python3 -I "$SCRIPT_DIR/constitution_mine_merge.py" merge "$M/base.tsv" "$M/constitution.tsv" "$1/constitution.tsv" "$M/conflicts.json" "$W" || exit 1
"$SCRIPT_DIR/constitution_mine_build.sh" "$1" "$W" 2> "$W/err" || { echo "$BASENAME: not taken in, your list is unchanged. $(tail -n 1 "$W/err"). Next: fix $M/constitution.tsv and run this again" >&2; exit 1; }
cp "$M/constitution.tsv" "$M/constitution.before.tsv"
cp "$W/constitution.sexpr" "$W/constitution.tsv" "$W/conflicts.json" "$W/CLAUDE.md" "$W/constitution.wm.jsonl" "$M/"
cp "$1/constitution.tsv" "$M/base.tsv"   # 最後に書く。途中で止まったら、次にもう一度取り込む
echo "$BASENAME: OK. Next: constitution_check.sh $1 text" >&2
