#!/usr/bin/env bash
# 憲法の命題のうち、まだ認めていないもの（新しい行・文が変わった行）だけを、LLint の画面（llint_review.sh）でヒトに読んでもらう。
# 答えは constitution.accept.jsonl に足す（1 行ずつの署名）。「直す」と答えた行は、一覧（constitution.tsv）に入れる前に端末で y/N を聞く。
# 入れたら（または答えがあれば）、一覧から CLAUDE.md と .wm を作り直す。全部の行が認められていれば、.wm に署名者が入る。
# exit code: 0 = まだの命題に全部答えた、1 = 途中でやめた・取りやめた、2 = 誤り。
set -euo pipefail
BASENAME="$(basename "$0")"
DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
if [ "$#" -ne 3 ]; then
  { echo "$BASENAME: Wrong number of arguments"
    echo "usage: $BASENAME <llint_bin_dir> <signer> <port>"
    echo "example: $BASENAME ~/projects/llint/bin kisaburo_y 8793"
    echo; awk 'NR>1 && /^#/{sub(/^# ?/,""); print; next} NR>1{exit}' "$0"; } >&2
  exit 2
fi
LL="$1"; SIGNER="$2"; PORT="$3"
[ -x "$LL/llint_review.sh" ] || { echo "$BASENAME: llint_review.sh not found in $LL" >&2; exit 2; }
TSV="$DIR/constitution.tsv"; ACC="$DIR/constitution.accept.jsonl"; W="$DIR/_review"
mkdir -p "$W"
{
  echo "input : $TSV, answers so far $ACC"
  echo "output: answers appended to $ACC (signer: $SIGNER); after a y/N, fixes go into $TSV; then $DIR/CLAUDE.md and constitution.wm.jsonl are rebuilt"
} >&2
"$DIR/constitution_review_input.sh" < "$TSV" > "$W/doc.json" 2>/dev/null
rc=0; "$LL/llint_review.sh" "$ACC" "$SIGNER" "$PORT" < "$W/doc.json" > "$W/session.jsonl" || rc=$?
[ "$rc" = 2 ] && exit 2
python3 "$DIR/constitution_review_fixes.py" < "$W/session.jsonl" > "$W/fixes.tsv"
if [ -s "$W/fixes.tsv" ]; then
  echo "$BASENAME: fixes you wrote (id, now → yours):" >&2
  awk -F'\t' '{printf "  %s\n    now : %s\n    new : %s\n", $1, $2, $3}' "$W/fixes.tsv" >&2
  printf '%s: put these into constitution.tsv? [y/N] ' "$BASENAME" >&2
  { read -r yn < /dev/tty; } 2>/dev/null || yn=""   # 端末が無ければ N
  if [ "$yn" = y ] || [ "$yn" = Y ]; then
    python3 "$DIR/constitution_review_fixes.py" apply "$W/fixes.tsv" < "$TSV" > "$W/constitution.tsv.new"
    mv "$W/constitution.tsv.new" "$TSV"
    echo "$BASENAME: constitution.tsv updated" >&2
  else
    echo "$BASENAME: not applied. The answers stay in $ACC; the rows stay unaccepted until the list has your text" >&2
    rc=1
  fi
fi
if [ -s "$W/session.jsonl" ]; then
  "$DIR/constitution_md_build.sh" < "$TSV" > "$DIR/CLAUDE.md" 2>/dev/null
  "$DIR/constitution_wm_build.sh" jibundev_constitution "$ACC" < "$TSV" > "$DIR/constitution.wm.jsonl" 2> "$W/wm.err"
  tail -1 "$W/wm.err" >&2
fi
echo "$BASENAME: done. Next: look at git diff in $(dirname "$DIR"), then commit" >&2
exit "$rc"
