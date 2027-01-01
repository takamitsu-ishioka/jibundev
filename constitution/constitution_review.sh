#!/usr/bin/env bash
# 憲法の命題のうち、まだ認めていないもの（新しい行・文が変わった行）だけを、LLint の画面（llint_review.sh）でヒトに読んでもらう。
# 答えは 1 行ずつの署名として足す。<author> は constitution.accept.jsonl（作者の署名。git で配る）、
# <user> は利用者の憲法（_mine/。constitution_mine_init.sh で作る）を読み、_mine/accept.jsonl に足す。利用者には、作者が認めた文のままの行は聞かない。
# 「直す」と答えた行は、<author> なら、正本（constitution.sexpr）に入れる前に端末で y/N を聞く。<user> なら、そのまま入れる（前の正本は _mine/constitution.before.sexpr に残す）。
# 入れたら（または答えがあれば）、正本から一覧・CLAUDE.md・.wm を作り直す。全部の行が認められていれば、.wm に署名者が入る。
# exit code: 0 = まだの命題に全部答えた、1 = 途中でやめた・取りやめた、2 = 誤り。
set -euo pipefail
BASENAME="$(basename "$0")"
DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
if [ "$#" -ne 5 ] || { [ "$2" != author ] && [ "$2" != user ]; } || ! [[ "$5" =~ ^(orig|[a-z]{2}(-[A-Z]{2})?)$ ]]; then
  { echo "$BASENAME: Wrong number of arguments, or not author|user"
    echo "usage: $BASENAME <llint_bin_dir> <author|user> <signer> <port> <orig|lang>"
    echo "  <orig|lang>: orig = 原文だけ。言語コード（例: en）= 原文の下に、その言語の訳を並べる（訳は表示だけ。認めるのは原文）"
    echo "example: $BASENAME ~/projects/llint/bin author kisaburo_y 8793 orig"
    echo "example: $BASENAME ~/llint/bin user taro 8793 en"
    echo; awk 'NR>1 && /^#/{sub(/^# ?/,""); print; next} NR>1{exit}' "$0"; } >&2
  exit 2
fi
LL="$1"; MODE="$2"; SIGNER="$3"; PORT="$4"; LANG_TR="$5"
[ -x "$LL/llint_review.sh" ] || { echo "$BASENAME: llint_review.sh not found in $LL" >&2; exit 2; }
SRC="$DIR/constitution.sexpr"; OUT="$DIR"; NAME=jibundev_constitution
AUTHOR="$DIR/constitution.accept.jsonl"; W="$DIR/_review"
if [ "$MODE" = user ]; then
  OUT="$DIR/_mine"; SRC="$OUT/constitution.sexpr"; USERS="$OUT/accept.jsonl"; NAME=my_constitution
  [ -f "$SRC" ] || { echo "$BASENAME: you have no constitution of your own. Next: constitution_mine_init.sh $DIR ~/.claude/CLAUDE.md" >&2; exit 2; }
fi
mkdir -p "$W"
LOG="$W/accept.all.jsonl"   # 画面に渡す記録。作者の署名の後に利用者の署名を並べる（後の答えが勝つ）
if [ "$MODE" = author ]; then ACC="$AUTHOR"; cat "$AUTHOR" > "$LOG"
else ACC="$USERS"; cat "$AUTHOR" "$USERS" > "$LOG"; fi
before="$(wc -l < "$LOG")"
# 画面で足された答えを、本当の記録へ移す。途中で止められても残すため、終わり方によらず行う
keep() { tail -n "+$((before + 1))" "$LOG" >> "$ACC"; before="$(wc -l < "$LOG")"; }
trap keep EXIT
{
  echo "input : $SRC, answers so far $ACC"
  echo "output: answers appended to $ACC (signer: $SIGNER); fixes go into $SRC (author: after a y/N), and the rest is rebuilt from it"
} >&2
"$DIR/constitution_source_export.sh" tsv < "$SRC" > "$W/now.tsv"
"$DIR/constitution_review_input.sh" < "$W/now.tsv" > "$W/doc.json" 2>/dev/null
if [ "$LANG_TR" != orig ]; then
  "$DIR/constitution_translate.sh" "$LANG_TR" < "$W/doc.json" > "$W/doc.tr.json" && mv "$W/doc.tr.json" "$W/doc.json" \
    || echo "$BASENAME: the translation failed; showing the original only" >&2
fi
rc=0; "$LL/llint_review.sh" "$LOG" "$SIGNER" "$PORT" < "$W/doc.json" > "$W/session.jsonl" || rc=$?
keep
[ "$rc" = 2 ] && exit 2
python3 "$DIR/constitution_review_fixes.py" < "$W/session.jsonl" > "$W/fixes.tsv"
if [ -s "$W/fixes.tsv" ]; then
  echo "$BASENAME: fixes you wrote (id, now → yours):" >&2
  awk -F'\t' '{printf "  %s\n    now : %s\n    new : %s\n", $1, $2, $3}' "$W/fixes.tsv" >&2
  if [ "$MODE" = user ]; then yn=y; cp "$SRC" "$OUT/constitution.before.sexpr"   # 本人が画面で書いた文を、本人の憲法に入れる。端末の無いところ（Claude Code）からも使う
  else
    printf '%s: put these into constitution.sexpr? [y/N] ' "$BASENAME" >&2
    { read -r yn < /dev/tty; } 2>/dev/null || yn=""   # 端末が無ければ N
  fi
  if [ "$yn" = y ] || [ "$yn" = Y ]; then
    python3 "$DIR/constitution_review_fixes.py" edits < "$W/fixes.tsv" | "$DIR/constitution_edit.sh" "$OUT" "$DIR/constitution.sexpr" "$NAME" "$LOG" 2> "$W/wm.err" || { cat "$W/wm.err" >&2; exit 2; }
    echo "$BASENAME: constitution.sexpr updated" >&2
  else
    echo "$BASENAME: not applied. The answers stay in $ACC; the rows stay unaccepted until the constitution has your text" >&2
    rc=1
  fi
fi
if [ -s "$W/session.jsonl" ]; then
  "$DIR/constitution_build.sh" "$OUT" "$NAME" "$LOG" 2> "$W/wm.err" || { cat "$W/wm.err" >&2; exit 2; }
  head -n 1 "$W/wm.err" >&2
fi
if [ "$MODE" = author ]; then echo "$BASENAME: done. Next: constitution_source_cut.sh $LL $DIR/constitution.sexpr opus (cuts the new sentences into words), look at git diff in $(dirname "$DIR"), then commit" >&2
else echo "$BASENAME: done. Next: $DIR/constitution_check.sh $DIR text" >&2; fi
exit "$rc"
