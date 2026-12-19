#!/usr/bin/env bash
# 憲法（CLAUDE.md）が、ヒトが 1 行ずつ認めた一覧（constitution.tsv）のままかを確かめる。LLM は使わず、何も変えない。
# 見ること: (1) 一覧の全部の行が、今の文のまま認められている（constitution.accept.jsonl）(2) CLAUDE.md が一覧から作ったものと同じ
# <text> はヒト向け。違いを stderr に出し、exit code で返す: 0 = 認めたまま、1 = 違う・確かめられない、2 = 引数の誤り。
# <hook> は Claude Code の SessionStart フック向け。違えば、ヒトの画面と Claude の両方に知らせる JSON を stdout に出す。
#   いつも 0 で終わる。止めると、憲法を直すための Claude Code まで使えなくなるため（2026-12-19）。
# 利用者の憲法（_mine/）があれば、それも同じように確かめ、作者の変更を取り込んだか、選んでいない行が無いかも見る。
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
look() {  # <一覧と CLAUDE.md のある場所> <署名の記録> <誰の憲法か>。見つけたことを found に足す
  if ! "$SCRIPT_DIR/constitution_wm_build.sh" check "$2" < "$1/constitution.tsv" > "$W/wm" 2> "$W/err" \
     || ! "$SCRIPT_DIR/constitution_md_build.sh" < "$1/constitution.tsv" > "$W/md" 2>> "$W/err"; then
    found="$found$3を確かめられませんでした: $(tail -n 1 "$W/err")。"; return
  fi
  rows="$(sed -n 's/^constitution_wm_build: not signed: //p' "$W/err")"
  [ -z "$rows" ] || found="$found$3に、ヒトが認めていない行があります（${rows%%. Next:*}）。"
  cmp -s "$W/md" "$1/CLAUDE.md" || { found="$found$3の CLAUDE.md が、一覧と違います。違いは $(diff "$W/md" "$1/CLAUDE.md" 2>/dev/null | grep -c '^[<>]' || true) 行です。"; diff "$W/md" "$1/CLAUDE.md" >> "$W/diff" 2>&1 || true; }
}
M="$1/_mine"
look "$1" "$1/constitution.accept.jsonl" "作者の憲法"
if [ -f "$M/constitution.tsv" ]; then
  cat "$1/constitution.accept.jsonl" "$M/accept.jsonl" > "$W/accept"
  look "$M" "$W/accept" "あなたの憲法"
  cmp -s "$M/base.tsv" "$1/constitution.tsv" || found="${found}作者の新しい憲法を、まだ取り込んでいません（constitution_mine_update.sh）。"
  n="$(python3 -I -c 'import json,sys; print(len(json.load(open(sys.argv[1], encoding="utf-8"))))' "$M/conflicts.json")"
  [ "$n" = 0 ] || found="${found}作者もあなたも変えた行が $n 行あります。どちらの文にするかを選んでください（constitution_mine_choose.sh）。それまでは、あなたの文が使われます。"
fi
if [ -z "$found" ]; then
  echo "$BASENAME: OK, the constitution is as accepted" >&2; exit 0
fi
if [ "$2" = text ]; then
  { echo "$BASENAME: $found"
    [ ! -s "$W/diff" ] || cat "$W/diff"
    echo "Next: undo the change, or accept it line by line with constitution_review.sh. To change the constitution, use your own list: constitution_mine_init.sh"; } >&2
  exit 1
fi
FOUND="$found" python3 -I -c '
import json, os
m = "JibunDev の憲法に、確かめてほしいことがあります。" + os.environ["FOUND"]
print(json.dumps({"systemMessage": m, "hookSpecificOutput": {"hookEventName": "SessionStart", "additionalContext": m + "最初の答えで、このことをユーザーに知らせる。憲法を直すか認めるかは、ユーザーが決める。作者のファイルは直接書き換えない。直すときは constitution_mine_init.sh で利用者の憲法（_mine/）を作り、_mine/constitution.tsv の行を直し、constitution_mine_build.sh で作り直す。認める・選ぶのはユーザー本人で、constitution_review.sh と constitution_mine_choose.sh の画面で行う。"}}, ensure_ascii=False))'
