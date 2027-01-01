#!/usr/bin/env bash
# 利用者の憲法（constitution_mine_*.sh）の試験。作者のリポジトリと利用者の clone を一時フォルダーに作り、更新は配布中の手順と同じ git pull --ff-only で行う。
# 見ること: 憲法を直した利用者でも更新が止まらない。触っていない行は新しくなり、直した行は残り、両方が変えた行は利用者が選ぶ。
# exit code: 0 = 全部通った、1 = 落ちたものがある。
set -uo pipefail
BASENAME="$(basename "$0")"
DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
if [ "$#" -ne 1 ] || [ ! -x "$1/llint_choice_review.sh" ]; then
  { echo "$BASENAME: Needs the bin directory of LLint"
    echo "usage: $BASENAME <llint_bin_dir>"
    echo "example: $BASENAME ~/projects/llint/bin"
    echo; awk 'NR>1 && /^#/{sub(/^# ?/,""); print; next} NR>1{exit}' "$0"; } >&2
  exit 2
fi
LL="$(cd "$1" && pwd)"; W="$(mktemp -d)"; trap 'rm -r -- "$W"' EXIT
export GIT_AUTHOR_NAME=t GIT_AUTHOR_EMAIL=t@example.com GIT_COMMITTER_NAME=t GIT_COMMITTER_EMAIL=t@example.com
fails=0; t() { if eval "$2"; then echo "ok   $1"; else echo "FAIL $1"; fails=$((fails+1)); fi; }
C0="$DIR"; A="$W/author"; U="$W/user"; AC="$A/constitution"; C="$U/constitution"; M="$C/_mine"
mkdir -p "$AC"; cp "$DIR"/constitution* "$DIR/CLAUDE.md" "$AC/"; printf '_*\n__pycache__/\n' > "$A/.gitignore"
git -C "$A" init -q -b main; git -C "$A" add -A; git -C "$A" commit -qm 1; git clone -q "$A" "$U"
text() { awk -F'\t' -v i="$2" '$1==i{print $5}' "$1"; }   # <一覧> <id>
edits() { "$C0/constitution_edit.sh" "$1" "$AC/constitution.sexpr" x "$AC/constitution.accept.jsonl" 2> "$W/ed"; }   # <正本のある場所> < 直し方
set_text() { python3 -c 'import json,sys; print(json.dumps({"op":"text","id":sys.argv[1],"text":sys.argv[2]}, ensure_ascii=False))' "$2" "$3" | edits "$1"; }   # <正本のある場所> <id> <文>
row() { python3 -c 'import json,sys; print(json.dumps({"op":"put","after":sys.argv[1],"row":{"id":sys.argv[2],"sec":sys.argv[3],"kind":"fact","text":sys.argv[4]}}, ensure_ascii=False))' "$@"; }   # <前の行> <id> <章> <文>
sign() { python3 - "$1" "$2" "$3" <<'P'
import hashlib, json, sys
p, i, x = sys.argv[1:]
open(p, "a", encoding="utf-8").write(json.dumps({"ts": "2026-12-20T00:00:00+09:00", "signer": "author", "id": i, "text": x, "sha256": hashlib.sha256(x.encode()).hexdigest(), "answer": "ok"}, ensure_ascii=False) + "\n")
P
}
author() {  # <id> <文> の組を変えて署名し、commit する
  while [ "$#" -gt 0 ]; do set_text "$AC" "$1" "$2"; sign "$AC/constitution.accept.jsonl" "$1" "$2"; shift 2; done; release
}
release() { "$AC/constitution_build.sh" "$AC" a "$AC/constitution.accept.jsonl" 2> "$W/rel" || { echo "FAIL release: $(cat "$W/rel")"; fails=$((fails+1)); }; git -C "$A" commit -qam next; }
mine() { set_text "$M" "$1" "$2"; sign "$M/accept.jsonl" "$1" "$2"; "$C/constitution_mine_build.sh" "$C" "$M" 2>/dev/null; }
same() { "$C/constitution_source_export.sh" tsv < "$M/constitution.sexpr" | cmp -s - "$M/constitution.tsv"; }
pull() { git -C "$U" pull -q --ff-only 2>/dev/null; }
update() { "$C/constitution_mine_update.sh" "$C" 2> "$W/up"; }
check() { "$C/constitution_check.sh" "$C" text 2> "$W/ck"; }
choose() {  # <id> <答えの JSON の続き> ...
  P=$(python3 -c 'import socket;s=socket.socket();s.bind(("127.0.0.1",0));print(s.getsockname()[1])'); : > "$W/err"
  PATH=/usr/bin:/bin "$C/constitution_mine_choose.sh" "$LL" "$C" tester "$P" 2> "$W/err" & pid=$!
  for _ in $(seq 100); do grep -q 'Open: ' "$W/err" && break; sleep 0.1; done
  TOK="$(sed -n 's/.*?t=//p' "$W/err" | head -1)"
  while [ "$#" -gt 0 ]; do curl -s -m 5 -o /dev/null -d "{\"t\":\"$TOK\",\"id\":\"$1\",$2}" "http://127.0.0.1:$P/answer"; shift 2; done
  curl -s -m 5 -o /dev/null -d "{\"t\":\"$TOK\"}" "http://127.0.0.1:$P/finish"; wait "$pid"; rc=$?
}

printf 'my own line\n@%s/CLAUDE.md\nlast line' "$C" > "$W/user.md"
t "no list of your own: update does nothing" 'update && [ ! -e "$M" ]'
# 作者のファイルを直接書き換えていた利用者: 中身は _mine/ に移り、更新が止まらなくなる
set_text "$C" p2 "私の p2"; sed -i 's/	更新は危険も増やす	/	一覧の方を直した文	/' "$C/constitution.tsv"; echo "手で足した行" >> "$C/CLAUDE.md"
"$C/constitution_mine_init.sh" "$C" "$W/user.md" 2>/dev/null
t "init: direct edits move to your list" '[ "$(text "$M/constitution.tsv" p2)" = "私の p2" ] && grep -q 手で足した行 "$M/CLAUDE.md.edited"'
t "init: an edit to the list is kept and told, but does not flow back" 'grep -q 一覧の方を直した文 "$M/constitution.tsv.edited" && ! grep -q 一覧の方を直した文 "$M/constitution.sexpr" "$M/constitution.tsv" "$M/CLAUDE.md"'
t "init: the author's files are back" '[ -z "$(git -C "$U" status --porcelain)" ]'
t "init: only the loading line changes" '[ "$(cat "$W/user.md")" = "$(printf "my own line\n@%s/CLAUDE.md\nlast line" "$M")" ]'
"$C/constitution_mine_init.sh" "$C" "$W/user.md" 2>/dev/null
t "init again: nothing changes" '[ "$(text "$M/constitution.tsv" p2)" = "私の p2" ] && [ "$(grep -c _mine "$W/user.md")" = 1 ]'
t "the changed row is not accepted yet" '! check && grep -q "あなたの憲法に、ヒトが認めていない行" "$W/ck"'
mine p2 "私の p2"; mine p1 "私の p1"; mine p3 "私の p3"
t "after signing: OK" check

# 書き換えを commit していた利用者: 同じように _mine/ に移り、作者の文が基準になる
V="$W/user2"; git clone -q "$A" "$V"; VC="$V/constitution"; set_text "$VC" p2 "commit した p2"; git -C "$V" commit -qam mine; echo "@$VC/CLAUDE.md" > "$W/user2.md"
"$VC/constitution_mine_init.sh" "$VC" "$W/user2.md" 2>/dev/null
t "init after a commit: moved, and the author's text is the base" '[ "$(text "$VC/_mine/constitution.tsv" p2)" = "commit した p2" ] && cmp -s "$VC/_mine/base.tsv" "$AC/constitution.tsv" && cmp -s "$VC/constitution.tsv" "$AC/constitution.tsv"'

# 作者の更新: p2・p3 は両方が変えた。b22 は作者だけ。行を 1 つ足し、1 つ消す
row b22 new1 二 作者が足した行 | edits "$AC"
sign "$AC/constitution.accept.jsonl" new1 "作者が足した行"
author p2 "作者の p2" p3 "作者の p3" b22 "作者の b22"
t "git pull --ff-only does not stop" pull
t "not taken in yet: told" '! check && grep -q まだ取り込んでいません "$W/ck"'
t "update works" update
L="$M/constitution.tsv"
t "a row only the author changed is new" '[ "$(text "$L" b22)" = "作者の b22" ]'
t "a row the author added is there, in place" '[ "$(grep -n -A1 "^b22" "$L" | tail -1 | cut -f5)" = "作者が足した行" ]'
t "a row only you changed stays" '[ "$(text "$L" p1)" = "私の p1" ]'
t "rows both changed stay yours" '[ "$(text "$L" p2)$(text "$L" p3)" = "私の p2私の p3" ] && grep -q "私の p2" "$M/CLAUDE.md"'
t "the two rows are told" '! check && grep -q "2 行あります" "$W/ck"'
t "update again: nothing changes" 'update && [ "$(python3 -c "import json;print(len(json.load(open(\"$M/conflicts.json\"))))")" = 2 ]'
choose p2 '"choice":"theirs"' p3 '"choice":"later"'
t "chose the new one; the other is left" '[ "$(text "$L" p2)$(text "$L" p3)" = "作者の p2私の p3" ]'
t "left: exit 1" '[ "$rc" = 1 ]'
choose p3 '"choice":"own","text":"二つを合わせた p3"'
t "wrote my own: all chosen, OK" '[ "$rc" = 0 ] && [ "$(text "$L" p3)" = "二つを合わせた p3" ] && check'

# 次の更新: 選んだ行をまた作者が変えた。作者が元に戻したら、選ぶ必要は無くなる
author p3 "作者の p3 二回目"; pull; update
t "changed again by the author: asked again" 'grep -q "1 rows for you" "$W/up" && [ "$(text "$L" p3)" = "二つを合わせた p3" ]'
author p3 "作者の p3"; pull; update
t "the author took it back: nothing to choose" '[ "$(cat "$M/conflicts.json")" = "{}" ] && check'

# 利用者が行を消し、行を足す。作者が同じ id の別の行を足す。作者が行を消す
LAST="$(tail -1 "$L" | cut -f1)"; { echo '{"op":"remove","id":"new1"}'; row "$LAST" zz1 八 私が足した行; } | edits "$M"; sign "$M/accept.jsonl" zz1 "私が足した行"; "$C/constitution_mine_build.sh" "$C" "$M" 2>/dev/null
row "$(tail -1 "$AC/constitution.tsv" | cut -f1)" zz1 八 作者の別の行 | edits "$AC"; sign "$AC/constitution.accept.jsonl" zz1 "作者の別の行"
author new1 "作者が足した行 改"; pull; update
t "same id, different rows: both stay" '[ "$(text "$L" my_zz1)$(text "$L" zz1)" = "私が足した行作者の別の行" ]'
t "a row you deleted and the author changed: not back until you choose" '[ -z "$(text "$L" new1)" ] && grep -q "1 rows for you" "$W/up"'
choose new1 '"choice":"mine"'
t "kept it deleted" '[ "$rc" = 0 ] && [ -z "$(text "$L" new1)" ]'
echo '{"op":"remove","id":"zz1"}' | edits "$AC"; release; pull; update
t "a row the author deleted goes away" '[ -z "$(text "$L" zz1)" ] && [ "$(text "$L" my_zz1)" = "私が足した行" ]'

# 壊れた正本: 取り込まず、何も変えない
S="$M/constitution.sexpr"; cp "$S" "$W/good"; sed -i '$d' "$S"; cp "$S" "$W/before"; author b22 "作者の b22 三"; pull
t "a broken constitution: refused, nothing changed" '! update && cmp -s "$S" "$W/before" && ! cmp -s "$M/base.tsv" "$C/constitution.tsv"'
cat "$W/good" > "$S"
t "fixed: taken in" 'update && [ "$(text "$L" b22)" = "作者の b22 三" ]'
cp "$S" "$W/before"; sed -i 's/	更新は危険も増やす	/	一覧だけ直した	/' "$L"; "$C/constitution_mine_build.sh" "$C" "$M" 2> "$W/bd"
t "the list edited by hand: kept and told, the constitution does not change" 'cmp -s "$S" "$W/before" && same && grep -q 一覧だけ直した "$M/_constitution.tsv.edited" && grep -q "hand edit" "$W/bd"'
t "after all this, your S-expressions and your list agree" same
t "sentences nobody changed keep their word trees" '[ "$("$C/constitution_source_export.sh" uncut < "$M/constitution.sexpr" | wc -l)" -lt $(( $("$DIR/constitution_source_export.sh" uncut < "$DIR/constitution.sexpr" | wc -l) + 12 )) ]'
# 2026-12-20 より前に作った _mine/: 正本が無い。知らせは出ず、次の更新で作られ、一覧は変わらない
check; R0="$(cat "$W/ck")"; cp "$L" "$W/before"; rm "$M/constitution.sexpr"; check; t "an older _mine/ without S-expressions: no new warning" '[ "$(cat "$W/ck")" = "$R0" ]'
update; t "the next update makes them, once; the list does not change" 'same && cmp -s "$L" "$W/before"'
# 作者の正本の方を直接書き換えていた利用者
Y="$W/user3"; git clone -q "$A" "$Y"; YC="$Y/constitution"; sed -i 's/("生物")/("いきもの")/' "$YC/constitution.sexpr"; echo "@$YC/CLAUDE.md" > "$W/user3.md"
"$YC/constitution_mine_init.sh" "$YC" "$W/user3.md" 2>/dev/null
t "init: edits to the author's S-expressions move to your list" 'grep -q "いきものではない" "$YC/_mine/constitution.tsv" && [ -z "$(git -C "$Y" status --porcelain)" ]'
t "the author's files were never touched" '[ -z "$(git -C "$U" status --porcelain)" ]'
if [ "$fails" = 0 ]; then echo "$BASENAME: all passed" >&2; else echo "$BASENAME: $fails failed" >&2; exit 1; fi
