#!/usr/bin/env bash
# 憲法（CLAUDE.md）が、ヒトが 1 行ずつ認めた一覧（constitution.tsv）のままかを確かめる。LLM は使わず、何も変えない。
# 見ること: (1) 一覧の全部の行が、今の文のまま認められている（作者の署名 constitution.accept.jsonl か、利用者の署名 _user.accept.jsonl。利用者のものが後なので勝つ）(2) CLAUDE.md が一覧から作ったものと同じ
# <text> はヒト向け。違いを stderr に出し、exit code で返す: 0 = 認めたまま、1 = 違う・確かめられない、2 = 引数の誤り。
# <hook> は Claude Code の SessionStart フック向け。違えば、ヒトの画面と Claude の両方に知らせる JSON を stdout に出す。
#   いつも 0 で終わる。止めると、憲法を直すための Claude Code まで使えなくなるため（2026-12-19）。
# 見分けられないもの: 一覧・記録・CLAUDE.md をそろって書き換えた場合。記録は git の履歴で確かめる。
set -euo pipefail
BASENAME="$(basename "$0")"
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd -P)"
if [ "$#" -ne 2 ] || [ ! -d "$1" ] || { [ "$2" != text ] && [ "$2" != hook ]; }; then
  { echo "$BASENAME: Needs an existing directory, and text or hook"
    echo "usage: $BASENAME <constitution_dir> <text|hook>"
    echo "example: $BASENAME ~/jibundev/constitution text"
    echo; awk 'NR>1 && /^#/{sub(/^# ?/,""); print; next} NR>1{exit}' "$0"; } >&2
  exit 2
fi
W="$(mktemp -d)"; trap 'rm -r -- "$W"' EXIT
found=""
cat "$1/constitution.accept.jsonl" > "$W/accept"
[ ! -f "$1/_user.accept.jsonl" ] || cat "$1/_user.accept.jsonl" >> "$W/accept"
if ! "$SCRIPT_DIR/constitution_wm_build.sh" check "$W/accept" < "$1/constitution.tsv" > "$W/wm" 2> "$W/err" \
   || ! "$SCRIPT_DIR/constitution_md_build.sh" < "$1/constitution.tsv" > "$W/md" 2>> "$W/err"; then
  found="憲法を確かめられませんでした: $(tail -n 1 "$W/err")"
else
  rows="$(sed -n 's/^constitution_wm_build: not signed: //p' "$W/err")"
  [ -z "$rows" ] || found="ヒトが認めていない行があります（${rows%%. Next:*}）。"
  cmp -s "$W/md" "$1/CLAUDE.md" || found="${found}CLAUDE.md が、ヒトが認めた一覧と違います。違いは $(diff "$W/md" "$1/CLAUDE.md" 2>/dev/null | grep -c '^[<>]' || true) 行です。"
fi
if [ -z "$found" ]; then
  echo "$BASENAME: OK, the constitution is as accepted" >&2; exit 0
fi
if [ "$2" = text ]; then
  { echo "$BASENAME: $found"
    [ ! -s "$W/md" ] || diff "$W/md" "$1/CLAUDE.md" || true
    echo "Next: undo the change, or accept it line by line with constitution_review.sh"; } >&2
  exit 1
fi
FOUND="$found" python3 -I -c '
import json, os
m = "JibunDev の憲法が、認めたときのままではありません。" + os.environ["FOUND"]
print(json.dumps({"systemMessage": m, "hookSpecificOutput": {"hookEventName": "SessionStart", "additionalContext": m + "最初の答えで、このことをユーザーに知らせる。憲法を直すか認めるかは、ユーザーが決める。直すときは constitution.tsv の行を直し、constitution_md_build.sh で CLAUDE.md を作り直す。認めるのはユーザー本人で、constitution_review.sh の画面で 1 行ずつ行う。"}}, ensure_ascii=False))'
