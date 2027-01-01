#!/usr/bin/env bash
# 憲法の正本（constitution.sexpr）をヒトが 1 行ずつ認めているか、ほかの形が正本のとおりかを確かめる。LLM は使わず、何も変えない。
# 見ること: (1) 正本の全部の行が、今の文のまま認められている（constitution.accept.jsonl）(2) 一覧（constitution.tsv）・CLAUDE.md・constitution.wm.jsonl が、正本から作ったものと同じ
# <text> はヒト向け。違いを stderr に出し、exit code で返す: 0 = 認めたまま、1 = 違う・確かめられない、2 = 引数の誤り。
# <hook> は Claude Code の SessionStart フック向け。憲法の直し方を Claude に伝え、違えばヒトの画面にも知らせる JSON を stdout に出す。
#   いつも 0 で終わる。止めると、憲法を直すための Claude Code まで使えなくなるため（2026-12-19）。
# 利用者の憲法（_mine/）があれば、それも同じように確かめ、作者の変更を取り込んだか、選んでいない行が無いかも見る。
# 見分けられないもの: 正本・記録・作ったものをそろって書き換えた場合。記録は git の履歴で確かめる。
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
  if [ ! -f "$1/constitution.sexpr" ]; then   # 2026-12-20 より前に作った _mine/。次の更新で作るので、知らせない
    [ "$1" = "$M" ] || { found="$found$3の正本（constitution.sexpr）がありません。"; return; }
    cat "$1/constitution.tsv" > "$W/tsv"
  elif ! "$SCRIPT_DIR/constitution_source_export.sh" tsv < "$1/constitution.sexpr" > "$W/tsv" 2> "$W/err"; then
    found="$found$3の正本を読めませんでした: $(tail -n 1 "$W/err")。"; return
  elif ! cmp -s "$W/tsv" "$1/constitution.tsv"; then
    found="$found$3の一覧（constitution.tsv）が、正本（constitution.sexpr）と違います。"; diff "$W/tsv" "$1/constitution.tsv" >> "$W/diff" 2>&1 || true
  fi
  if ! "$SCRIPT_DIR/constitution_wm_build.sh" check "$2" < "$W/tsv" > "$W/wm" 2> "$W/err" \
     || ! "$SCRIPT_DIR/constitution_md_build.sh" < "$W/tsv" > "$W/md" 2>> "$W/err"; then
    found="$found$3を確かめられませんでした: $(tail -n 1 "$W/err")。"; return
  fi
  rows="$(sed -n 's/^constitution_wm_build: not signed: //p' "$W/err")"
  [ -z "$rows" ] || found="$found$3に、ヒトが認めていない行があります（${rows%%. Next:*}）。"
  # 1 行目は名前と署名者なので比べない
  cmp -s <(tail -n +2 "$W/wm") <(tail -n +2 "$1/constitution.wm.jsonl" 2>/dev/null) || found="$found$3の constitution.wm.jsonl が、正本と違います。"
  cmp -s "$W/md" "$1/CLAUDE.md" || { found="$found$3の CLAUDE.md が、正本と違います。違いは $(diff "$W/md" "$1/CLAUDE.md" 2>/dev/null | grep -c '^[<>]' || true) 行です。"; diff "$W/md" "$1/CLAUDE.md" >> "$W/diff" 2>&1 || true; }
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
if [ "$2" = text ]; then
  [ -n "$found" ] || { echo "$BASENAME: OK, the constitution is as accepted" >&2; exit 0; }
  { echo "$BASENAME: $found"
    [ ! -s "$W/diff" ] || cat "$W/diff"
    echo "Next: undo the change, or accept it line by line with constitution_review.sh. To change the constitution, make your own: constitution_mine_init.sh"; } >&2
  exit 1
fi
FOUND="$found" C="$(cd "$1" && pwd)" SIGNER="$(id -un)" python3 -I -c '
import json, os
found, c, signer = os.environ["FOUND"], os.environ["C"], os.environ["SIGNER"]
ll = os.path.join(os.path.dirname(os.path.dirname(c)), "llint", "bin")
how = (f"JibunDev の憲法を直す・認める・選ぶときの手順（C={c} L={ll}）: 作者のファイル（$C の直下）は書き換えない。"
       "(1) $C/constitution_mine_init.sh $C ~/.claude/CLAUDE.md で、利用者の憲法 $C/_mine を作る（もうあれば変わらない）。"
       "(2) 正本 $C/_mine/constitution.sexpr を、$C/constitution_edit.sh で直す（直し方の書き方は、引数なしで実行すると出る。引数は $C/_mine $C/constitution.sexpr my_constitution $C/_mine/accept.jsonl）。一覧・CLAUDE.md・.wm は正本から作るものなので、直接書き換えない。足す行の id は my_ で始める。その後 $C/constitution_mine_build.sh $C $C/_mine。"
       f"(3) ユーザー本人が、画面で認める: $C/constitution_review.sh $L user {signer} 8793 <orig|lang>。"
       f"作者もユーザーも変えた行は、画面で選ぶ: $C/constitution_mine_choose.sh $L $C {signer} 8795。"
       "見るだけなら $C/constitution_view.sh $L <orig|lang>。<orig|lang> は、ユーザーが日本語以外で話していればその言語コード（例: en。原文の下に訳を並べる）、日本語なら orig。"
       f"画面の道具はユーザーを待つので、バックグラウンドで動かす。代わりに答えない。L が無ければ make -C {os.path.dirname(c)} build。")
out = {"hookSpecificOutput": {"hookEventName": "SessionStart", "additionalContext": how}}
if found:
    m = "JibunDev の憲法に、確かめてほしいことがあります。" + found
    out["systemMessage"] = m
    out["hookSpecificOutput"]["additionalContext"] = m + "最初の答えで、このことをユーザーに知らせる。どうするかは、ユーザーが決める。" + how
print(json.dumps(out, ensure_ascii=False))'
