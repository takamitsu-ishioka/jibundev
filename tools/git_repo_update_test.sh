#!/bin/bash
# bin/git_repo_update.sh の試験。作者と利用者のリポジトリを一時フォルダーに作る。exit code: 0 = 全部通った、1 = 落ちたものがある、2 = 引数の誤り。
set -uo pipefail
BASENAME="$(basename "$0")"; T="$(cd "$(dirname "${BASH_SOURCE[0]}")/../bin" && pwd)/git_repo_update.sh"
if [ "$#" -ne 0 ]; then echo "$BASENAME: no arguments" >&2; echo "usage: $BASENAME" >&2; exit 2; fi
W="$(mktemp -d)"; trap 'rm -r -- "$W"' EXIT; export HOME="$W" GIT_AUTHOR_NAME=t GIT_AUTHOR_EMAIL=t@example.com GIT_COMMITTER_NAME=t GIT_COMMITTER_EMAIL=t@example.com
fails=0; t() { if eval "$2"; then echo "ok   $1"; else echo "FAIL $1"; fails=$((fails+1)); fi; }
A="$W/a"; U="$W/u"; mkdir "$A"; git -C "$A" init -q -b main
for f in same both clash gone.txt mygone mode; do printf '#!/bin/bash\necho 1\necho 2\necho 3\necho 4\necho 5\necho 6\n' > "$A/$f"; done
printf 'if true; then\n  a=1\nfi\nb=1\nc=1\nd=1\n' > "$A/syntax.sh"; chmod +x "$A/mode"; printf 'a\0b' > "$A/bin.dat"; echo '_*' > "$A/.gitignore"
release() { git -C "$A" add -A; git -C "$A" commit -qm "$1"; }
release 1; git clone -q "$A" "$U"; up() { "$T" "$U" > "$W/out" 2> "$W/err"; }
t "already the newest" 'up && grep -q "already the newest" "$W/err"'
echo author > "$A/same"; release 2
t "nothing of yours: just updated" 'up && [ "$(cat "$U/same")" = author ] && [ -z "$(git -C "$U" status --porcelain)" ] && [ ! -e "$U/.git/before_update" ]'
# 利用者が直す
echo mine >> "$U/same"; sed -i 's/echo 6/echo mine6/' "$U/both"; sed -i 's/echo 1/echo mine1/' "$U/clash"; echo mine >> "$U/gone.txt"; rm "$U/mygone"; echo mine > "$U/_secret"; echo mine > "$U/new"; printf 'mine\0' > "$U/bin.dat"
sed -i 's/^if true; then/if true; then :/; s/^d=1/fi/' "$U/syntax.sh"; sed -i 's/echo 6/echo mine6/' "$U/mode"
git -C "$U" add both; git -C "$U" commit -qm "my commit"; H="$(git -C "$U" rev-parse HEAD)"
# 作者が直す
sed -i 's/echo 1/echo author1/' "$A/both" "$A/clash" "$A/mode" "$A/mygone"; rm "$A/gone.txt"; echo author > "$A/new"; echo author > "$A/other"; printf 'author\0' > "$A/bin.dat"; sed -i 's/^b=1/b=2/' "$A/syntax.sh"; release 3
t "updated" 'up && [ "$(git -C "$U" rev-parse HEAD)" = "$(git -C "$A" rev-parse HEAD)" ]'
t "a new file comes in" '[ "$(cat "$U/other")" = author ]'
t "only you changed it: yours" '[ "$(tail -1 "$U/same")" = mine ] && grep -qP "^mine\tsame$" "$W/out"'
t "both changed, different lines: joined" 'grep -q author1 "$U/both" && grep -q mine6 "$U/both" && grep -qP "^merged\tboth$" "$W/out"'
t "both changed, the same line: yours, told, no marks" 'grep -q mine1 "$U/clash" && ! grep -q "<<<<" "$U/clash" && grep -qP "^kept\tclash$" "$W/out" && grep -q clash "$W/err"'
t "joining would break the syntax: yours" 'grep -qP "^kept\tsyntax.sh$" "$W/out" && grep -q "^b=1" "$U/syntax.sh"'
t "the author deleted it, you changed it: yours" '[ "$(tail -1 "$U/gone.txt")" = mine ]'
t "you deleted it, the author changed it: stays deleted" '[ ! -e "$U/mygone" ]'
t "both added it: yours" '[ "$(cat "$U/new")" = mine ] && grep -qP "^kept\tnew$" "$W/out"'
t "not text: yours" 'cmp -s "$U/bin.dat" <(printf "mine\0")'
t "permissions stay" '[ -x "$U/mode" ] && [ ! -x "$U/both" ]'
t "files outside git are not touched" '[ "$(cat "$U/_secret")" = mine ]'
t "what you had is kept, and your commit too" 'grep -q mine1 "$U"/.git/before_update/*/clash && [ "$(git -C "$U" rev-parse "$(git -C "$U" branch --list "before_update_*" --format="%(refname)")")" = "$H" ]'
S1="$(git -C "$U" status --porcelain | sha256sum)"; t "again: nothing changes" 'up && [ "$(git -C "$U" status --porcelain | sha256sum)" = "$S1" ]'
echo more > "$A/other"; release 4; mv "$A" "$W/away"; t "offline: not updated, nothing changed" '! up && [ "$(git -C "$U" status --porcelain | sha256sum)" = "$S1" ] && grep -q "nothing was changed" "$W/err"'; mv "$W/away" "$A"
ln -sf /dev/null "$U/other"; t "a link: refused, nothing changed" '! up && [ -L "$U/other" ]'; git -C "$U" checkout -q -- other
t "the next update works" 'up && [ "$(cat "$U/other")" = more ] && grep -q mine1 "$U/clash"'
if [ "$fails" = 0 ]; then echo "$BASENAME: all passed" >&2; else echo "$BASENAME: $fails failed" >&2; cat "$W/out" "$W/err" >&2; exit 1; fi
