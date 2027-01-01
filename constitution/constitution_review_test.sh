#!/usr/bin/env bash
# constitution_review.sh と constitution_check.sh の試験。憲法の写しを一時フォルダーに作り、ブラウザーの代わりに HTTP で答えを送る。
# 見ること: 利用者が憲法を書き換える → 知らせが出る → 自分で認める → 知らせが消える。作者の署名は変わらない。
# exit code: 0 = 全部通った、1 = 落ちたものがある。
set -uo pipefail
BASENAME="$(basename "$0")"
DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
if [ "$#" -ne 1 ] || [ ! -x "$1/llint_review.sh" ]; then
  { echo "$BASENAME: Needs the bin directory of LLint"
    echo "usage: $BASENAME <llint_bin_dir>"
    echo "example: $BASENAME ~/projects/llint/bin"
    echo; awk 'NR>1 && /^#/{sub(/^# ?/,""); print; next} NR>1{exit}' "$0"; } >&2
  exit 2
fi
LL="$(cd "$1" && pwd)"; W="$(mktemp -d)"; trap 'rm -r -- "$W"' EXIT
C="$W/constitution"; mkdir "$C"; cp "$DIR"/constitution* "$DIR/CLAUDE.md" "$C/"; M="$C/_mine"
fails=0; t() { if eval "$2"; then echo "ok   $1"; else echo "FAIL $1"; fails=$((fails+1)); fi; }
check() { "$C/constitution_check.sh" "$C" text > /dev/null 2>&1; }
edit() { echo "{\"op\":\"text\",\"id\":\"p2\",\"old\":\"$2\",\"text\":\"$3\"}" | "$C/constitution_edit.sh" "$1" "$C/constitution.sexpr" x "$C/constitution.accept.jsonl" 2>/dev/null; }   # <場所> <前> <後>
review() {  # <mode> <answer の JSON の続き> <finish|abort>。rc に終了コードを入れる
  P=$(python3 -c 'import socket;s=socket.socket();s.bind(("127.0.0.1",0));print(s.getsockname()[1])')
  : > "$W/err"   # 前の回の URL を読まない
  PATH=/usr/bin:/bin setsid "$C/constitution_review.sh" "$LL" "$1" tester "$P" orig > /dev/null 2> "$W/err" < /dev/null & pid=$!
  for _ in $(seq 100); do grep -q 'Open: ' "$W/err" && break; sleep 0.1; done
  TOK="$(sed -n 's/.*?t=//p' "$W/err" | head -1)"
  for x in "/answer|{\"t\":\"$TOK\",\"id\":\"p2\",$2}" "/$3|{\"t\":\"$TOK\"}"; do
    curl -s -m 5 -o /dev/null -H 'Content-Type: application/json' -d "${x#*|}" "http://127.0.0.1:$P${x%%|*}"
  done
  wait "$pid"; rc=$?
}
A0="$(sha256sum < "$C/constitution.accept.jsonl")"
same_author() { [ "$(sha256sum < "$C/constitution.accept.jsonl")" = "$A0" ]; }
OLD='ユーザーの多くはプログラマーではない'; MINE='ユーザーは私一人である'
t "as shipped: OK" check
"$C/constitution_review.sh" "$LL" user tester 1 orig > /dev/null 2>&1 < /dev/null; t "no list of your own yet: refused" "[ $? = 2 ]"
echo "@$C/CLAUDE.md" > "$W/user.md"; "$C/constitution_mine_init.sh" "$C" "$W/user.md" 2>/dev/null
t "a list of your own, not changed yet: OK" check
edit "$M" "$OLD" "$MINE"
t "the user changed a row: not OK" '! check'
t "the hook says so, and exits 0" '"$C/constitution_check.sh" "$C" hook | grep -q systemMessage'
review user '"answer":"later"' abort
t "stopped: exit 1, still not OK" '[ "$rc" = 1 ] && ! check'
t "only the changed row is asked" 'grep -q "llint_review: 1 of " "$W/err"'
t "the answer before stopping is kept" '[ "$(wc -l < "$M/accept.jsonl")" = 1 ]'
review user '"answer":"ok"' finish
t "the user accepted it: exit 0, OK" '[ "$rc" = 0 ] && check'
t "the hook shows the user nothing, but tells Claude how" 'H="$("$C/constitution_check.sh" "$C" hook)"; ! grep -q systemMessage <<< "$H" && grep -q constitution_mine_init.sh <<< "$H"'
t "the author's signatures are untouched" same_author
t "the .wm names both signers" 'head -1 "$M/constitution.wm.jsonl" | grep -q "kisaburo_y, tester"'
( unset DISPLAY; PATH=/usr/bin:/bin "$C/constitution_view.sh" "$LL" orig 2>/dev/null )
t "the view shows your own list and records nothing" 'grep -q "$MINE" "$C/_review/view.html" && grep -q "\"view\": true" "$C/_review/view.html" && check'
echo "- 勝手に足した行" >> "$M/CLAUDE.md"
t "CLAUDE.md changed by hand: not OK" '! check'
"$C/constitution_mine_build.sh" "$C" "$M" 2>/dev/null; t "rebuilt from the S-expressions: OK again" check
sed -i "s/$MINE/こっそり変えた文/" "$M/constitution.sexpr"; t "the S-expressions changed alone: not OK" '! check'
"$C/constitution_mine_build.sh" "$C" "$M" 2>/dev/null; t "the S-expressions are never overwritten by the list" '[ "$(grep -c こっそり "$M/constitution.sexpr")" -gt 0 ]'
cat "$C/constitution.accept.jsonl" "$M/accept.jsonl" > "$W/acc"; "$C/constitution_build.sh" "$M" my_constitution "$W/acc" 2>/dev/null
t "built from the S-expressions: the text reaches CLAUDE.md, and must be accepted" 'grep -q こっそり "$M/CLAUDE.md" && ! check'
edit "$M" こっそり変えた文 "$MINE"; t "put back: OK" check
edit "$M" "$MINE" "$OLD"
t "back to the author's text after signing another: asks again" '! check'
review user '"answer":"fix","new_text":"直した文"' finish
t "the user's fix goes into their own list: OK" '[ "$rc" = 0 ] && check && grep -q "直した文" "$M/CLAUDE.md" && grep -q 多く "$M/constitution.before.sexpr" && grep -q "直した文" "$M/constitution.sexpr"'
rm -r "$M"; edit "$C" "$OLD" "$MINE"
review author '"answer":"fix","new_text":"直した文"' finish
t "the author's fix without a terminal is not applied: exit 1" '[ "$rc" = 1 ] && grep -q "$MINE" "$C/constitution.tsv"'
review author '"answer":"ok"' finish
t "author mode signs the shipped file only" '[ "$rc" = 0 ] && check && ! same_author && [ ! -e "$M" ]'
if [ "$fails" = 0 ]; then echo "$BASENAME: all passed" >&2; else echo "$BASENAME: $fails failed" >&2; exit 1; fi
