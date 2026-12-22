#!/bin/bash
# claude_start_hook_add.sh の試験。一時フォルダーの設定だけを使う。exit code: 0 = 全部通った、1 = 落ちたものがある、2 = 引数の誤り。
set -uo pipefail
BASENAME="$(basename "$0")"; DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
if [ "$#" -ne 0 ]; then echo "$BASENAME: no arguments" >&2; echo "usage: $BASENAME" >&2; exit 2; fi
W="$(mktemp -d)"; trap 'rm -r -- "$W"' EXIT
fails=0; t() { if eval "$2"; then echo "ok   $1"; else echo "FAIL $1"; fails=$((fails+1)); fi; }
add() { "$DIR/claude_start_hook_add.sh" "$1" "$2" 2>/dev/null; }
q() { python3 -I -c 'import json,sys; d=json.load(open(sys.argv[1])); print(eval(sys.argv[2]))' "$1" "$2"; }
S="$W/new/settings.json"
t "no file: made" 'add "$S" "a b" && [ "$(q "$S" "d[\"hooks\"][\"SessionStart\"][0][\"hooks\"][0][\"command\"]")" = "a b" ] && [ ! -e "$S.before_jibundev" ]'
S="$W/s.json"; echo '{"theme":"auto","model":"x","hooks":{"Stop":[{"hooks":[{"type":"command","command":"mine"}]}],"SessionStart":[{"hooks":[{"type":"command","command":"other"}]}]}}' > "$S"; chmod 600 "$S"; cp "$S" "$W/orig"
t "added next to yours; the rest is the same" 'add "$S" "a b" && [ "$(q "$S" "d[\"theme\"]+d[\"model\"]+d[\"hooks\"][\"Stop\"][0][\"hooks\"][0][\"command\"]+d[\"hooks\"][\"SessionStart\"][0][\"hooks\"][0][\"command\"]+str(len(d[\"hooks\"][\"SessionStart\"]))")" = autoxmineother2 ]'
t "the original is kept, with the same permission" 'cmp -s "$S.before_jibundev" "$W/orig" && [ "$(stat -c %a "$S")" = 600 ]'
cp "$S" "$W/once"; add "$S" "a b"; t "again: nothing changes" 'cmp -s "$S" "$W/once"'
add "$S" "c"; t "the first original stays" 'cmp -s "$S.before_jibundev" "$W/orig"'
echo '{broken' > "$W/b.json"; t "broken JSON: refused, unchanged" '! add "$W/b.json" x && [ "$(cat "$W/b.json")" = "{broken" ]'
echo '{"hooks":[]}' > "$W/c.json"; t "unexpected shape: refused, unchanged" '! add "$W/c.json" x && [ "$(cat "$W/c.json")" = "{\"hooks\":[]}" ]'
S="$W/e.json"; echo '{"hooks":{"SessionStart":[{"hooks":[{"type":"command","command":"x"}]}]}}' > "$S"
t "claude_hook_add: another event, next to the rest" '"$DIR/claude_hook_add.sh" "$S" PreCompact 60 "save" 2>/dev/null && [ "$(q "$S" "d[\"hooks\"][\"PreCompact\"][0][\"hooks\"][0][\"command\"]+str(d[\"hooks\"][\"PreCompact\"][0][\"hooks\"][0][\"timeout\"])+d[\"hooks\"][\"SessionStart\"][0][\"hooks\"][0][\"command\"]")" = save60x ]'
t "claude_hook_add: wrong timeout refused" '! "$DIR/claude_hook_add.sh" "$S" PreCompact 0 "save" 2>/dev/null'
if [ "$fails" = 0 ]; then echo "$BASENAME: all passed" >&2; else echo "$BASENAME: $fails failed" >&2; exit 1; fi
