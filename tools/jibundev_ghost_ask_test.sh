#!/bin/bash
# bin/jibundev_ghost_ask.sh の試験。Ghost は偽物（渡された引数を出すだけ）、LLint は本物を使う。LLM は呼ばない。HOME は一時フォルダーにする。
# exit code: 0 = 全部通った、1 = 落ちたものがある、2 = 引数の誤り。
set -uo pipefail
BASENAME="$(basename "$0")"; REPO="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
if [ "$#" -ne 1 ] || [ ! -x "$1/llint_cache_issue.sh" ]; then
  { echo "$BASENAME: Needs the bin directory of LLint"; echo "usage: $BASENAME <llint_bin_dir>"; echo "example: $BASENAME ~/projects/llint/bin"
    echo; awk 'NR>1 && /^#/{sub(/^# ?/,""); print; next} NR>1{exit}' "$0"; } >&2; exit 2
fi
LL="$(cd "$1" && pwd)"; W="$(mktemp -d)"; trap 'rm -r -- "$W"' EXIT; REAL_HOME="$HOME"; export HOME="$W"
fails=0; t() { if eval "$2"; then echo "ok   $1"; else echo "FAIL $1"; fails=$((fails+1)); fi; }
mkdir -p "$W/jibundev/bin" "$W/jibundev/constitution" "$W/llint" "$W/ghost/bin" "$W/work" "$W/.claude"
cp "$REPO/bin/jibundev_ghost_ask.sh" "$W/jibundev/bin/"; cp "$REPO"/constitution/constitution* "$REPO/constitution/CLAUDE.md" "$W/jibundev/constitution/"; ln -s "$LL" "$W/llint/bin"
ask() { echo 問い | "$W/jibundev/bin/jibundev_ghost_ask.sh" "$W/work" sonnet 2> "$W/err"; }
t "Ghost is not installed: says so" '! ask && grep -q "not installed" "$W/err"'
printf '#!/bin/bash\necho "$@"; cat; exit "${FAKE_RC:-0}"\n' > "$W/ghost/bin/ghost_ask.sh"; chmod +x "$W/ghost/bin/ghost_ask.sh"
t "the author's constitution: passed on as an inside question" '[ "$(ask)" = "$(id -un) $W/work sonnet $W/.ghost_constitution
問い" ] && cmp -s "$W/.ghost_constitution/CLAUDE.md" "$W/jibundev/constitution/CLAUDE.md"'
cp "$(dirname "$LL")/../ghost/bin/"ghost_taught_print.* "$W/ghost/bin/" 2>/dev/null || cp "$REAL_HOME"/ghost/bin/ghost_taught_print.* "$W/ghost/bin/"
mkdir "$W/_taught"; echo '{"question":"酒は","answer":"泡盛"}' > "$W/_taught/taught.jsonl"
t "what you taught is beside the copy, and the copy still passes LLint" 'ask > /dev/null && grep -q 泡盛 "$W/.ghost_constitution/taught.md" && "$LL/llint_cache_check.sh" "$W/.ghost_constitution" 2>/dev/null'
t "written only when it changes" 'touch -d 2020-01-01 "$W/.ghost_constitution/taught.md"; ask > /dev/null; [ "$(date -r "$W/.ghost_constitution/taught.md" +%Y)" = 2020 ]'
rm -r "$W/_taught"; t "nothing taught any more: it is gone" 'ask > /dev/null; [ ! -e "$W/.ghost_constitution/taught.md" ]'
t "the exit code is Ghost's" '(export FAKE_RC=3; ask > /dev/null; [ $? = 3 ])'
C="$W/jibundev/constitution"; echo "@$C/CLAUDE.md" > "$W/.claude/CLAUDE.md"; "$C/constitution_mine_init.sh" "$C" "$W/.claude/CLAUDE.md" 2>/dev/null
echo '{"op":"text","id":"p2","text":"ユーザーは私一人である"}' | "$C/constitution_edit.sh" "$C/_mine" "$C/constitution.sexpr" my_constitution "$C/_mine/accept.jsonl" 2>/dev/null
t "your own, not accepted yet: no answer" '[ -z "$(ask)" ] && grep -q "not accepted" "$W/err"'
echo '{"ts":"2026-12-20T00:00:00+09:00","signer":"me","id":"p2","text":"ユーザーは私一人である","answer":"ok"}' >> "$C/_mine/accept.jsonl"; "$C/constitution_mine_build.sh" "$C" "$C/_mine" 2>/dev/null
t "your own, accepted: Ghost reads yours" 'ask > /dev/null && grep -q ユーザーは私一人である "$W/.ghost_constitution/CLAUDE.md"'
if [ "$fails" = 0 ]; then echo "$BASENAME: all passed" >&2; else echo "$BASENAME: $fails failed" >&2; cat "$W/err" >&2; exit 1; fi
