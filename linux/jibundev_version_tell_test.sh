#!/bin/bash
# jibundev_version_tell.sh の試験。一時フォルダーの git だけを使い、本物の更新の道具（git_repo_update.sh）で更新する。
# exit code: 0 = 全部通った、1 = 落ちたものがある、2 = 引数の誤り。
set -uo pipefail
BASENAME="$(basename "$0")"; DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
if [ "$#" -ne 0 ]; then echo "$BASENAME: no arguments" >&2; echo "usage: $BASENAME" >&2; exit 2; fi
W="$(mktemp -d)"; trap 'rm -rf -- "$W"' EXIT
export GIT_CONFIG_GLOBAL=/dev/null GIT_AUTHOR_NAME=t GIT_AUTHOR_EMAIL=t@example.com GIT_COMMITTER_NAME=t GIT_COMMITTER_EMAIL=t@example.com
fails=0; t() { if eval "$2"; then echo "ok   $1"; else echo "FAIL $1"; fails=$((fails+1)); fi; }
A="$W/author"; U="$W/user"; tell() { "$DIR/jibundev_version_tell.sh" "$U"; }; up() { "$DIR/../bin/git_repo_update.sh" "$U" >/dev/null 2>&1; }
add() { echo "$2" > "$1/$2"; git -C "$1" add -A; git -C "$1" commit -qm "$2"; }; short() { git -C "$1" rev-parse --short HEAD; }
git init -q -b main "$A"; add "$A" one; git clone -q "$A" "$U"
t "never updated: silent, exit 0" 'o="$(tell)" && [ -z "$o" ]'
v1="$(short "$A")"; add "$A" two; add "$A" three; v3="$(short "$A")"; up; o="$(tell)"
t "updated: from, to and how many" '[[ "$o" == *"$v1 から $v3 "*"変更 2 件"* ]]'
t "the command in the line lists just those" '[ "$(eval "${o##*: }" | cut -d" " -f2 | tr "\n" " ")" = "three two " ]'
up; t "already the newest: still the last update" '[ "$(tell)" = "$o" ]'
add "$U" mine; add "$A" four; v4="$(short "$A")"; up; o="$(tell)"
t "with a commit of your own: only what the author changed" '[[ "$o" == *" から $v4 "*"変更 1 件"* ]] && [ "$(eval "${o##*: }" | cut -d" " -f2)" = four ]'
mkdir "$W/plain"; t "not a git folder: silent, exit 0" 'o="$("$DIR/jibundev_version_tell.sh" "$W/plain")" && [ -z "$o" ]'
if [ "$fails" -eq 0 ]; then echo "$BASENAME: all ok. Next: nothing." >&2; else echo "$BASENAME: $fails failed. Next: read the FAIL lines above." >&2; exit 1; fi
