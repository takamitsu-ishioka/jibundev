#!/bin/bash
# JibunDev の Linux 側を構築する。何度実行しても同じ状態になる（冪等）。
#   1. 基本ツール（git, make, curl）を入れる（無ければ）
#   2. Claude Code を公式の方法で入れる（無ければ）
#   3. ~/.claude/CLAUDE.md から、このリポジトリの憲法を読み込ませる（@ による読み込み）
#      あわせて、利用者が「許可なしで送ってよい」と決めたものの記録 ~/.claude/jibundev_send_ok.md を作り（無ければ）、読み込ませる
#      （憲法 六。記録は利用者のもので、リポジトリには入れない）
#      利用者の憲法（constitution/_mine/）があれば、作者の変更を 1 行ずつ取り込み、そちらを読み込ませる
#   4. 標準の道具（<repo>/bin）を PATH に足し、Windows のブラウザでログインできるようにする（BROWSER）
#      端末を開いたら、Claude Code の始め方を 1 行だけ案内する（端末と Claude Code は束ねない）
#   5. 作業用のフォルダー ~/work を作る
#   6. Linux の自動更新を止める（Linux の更新はヒトが決めたときにだけ行う。docs/decisions.md 2026-12-10）。Claude Code の自動更新は止めない
#   7. LLint・Ghost・PLATON を、このリポジトリの隣に入れる
#      LLint = 憲法を眺める・認める・選ぶ画面（WorldModelExplorer）。Ghost = 自分の分身への質問（bin/jibundev_ghost_ask.sh）。
#      PLATON = 対話を動くページにする Claude Code のスキル。どれも、LAN への公開や常駐はしない
#      あわせて、このリポジトリの skills/ にあるスキル（JibunNet = 自分の PC・スマホ・AI のつなぎ方の考え方）もつなぐ
#   8. 会話を始めるときに憲法を確かめる部品を、Claude Code の設定に足す
#      7 と 8 は、できなくても構築を止めない（無くても JibunDev は使える）
# 既存のファイルは消さない。~/.claude/CLAUDE.md に利用者が書いた行も残す。
set -euo pipefail

BASENAME="$(basename "$0")"
usage() {
  {
    echo "$BASENAME: $1"
    echo "usage: $BASENAME <repo_dir> [--dry-run]"
    echo "example: $BASENAME ~/jibundev"
    echo
    awk 'NR>1 && /^#/{sub(/^# ?/,""); print; next} NR>1{exit}' "$0"
  } >&2
}

DRY_RUN=false
ARGS=()
for a in "$@"; do
  case "$a" in
    --dry-run) DRY_RUN=true ;;
    --*) usage "Unknown option: $a"; exit 1 ;;
    *) ARGS+=("$a") ;;
  esac
done
[ "${#ARGS[@]}" -eq 1 ] || { usage "Wrong number of arguments"; exit 1; }
REPO_DIR="$(cd "${ARGS[0]}" && pwd)"
CONSTITUTION="$REPO_DIR/constitution/CLAUDE.md"
[ -f "$CONSTITUTION" ] || { echo "$BASENAME: constitution not found: $CONSTITUTION" >&2; exit 1; }

CLAUDE_MD="$HOME/.claude/CLAUDE.md"
MINE="$REPO_DIR/constitution/_mine"
[ ! -f "$MINE/constitution.tsv" ] || CONSTITUTION="$MINE/CLAUDE.md"
IMPORT_LINE="@$CONSTITUTION"
HOMES_DIR="$(dirname "$REPO_DIR")"
PLATON_SKILL="$HOME/.claude/skills/platon"
JIBUNNET_SKILL="$HOME/.claude/skills/jibunnet"
SETTINGS="$HOME/.claude/settings.json"
SEND_OK="$HOME/.claude/jibundev_send_ok.md"
SEND_OK_LINE="@$SEND_OK"
TOOLS_DIR="$REPO_DIR/bin"
BROWSER_SCRIPT="$TOOLS_DIR/browser.sh"
OLD_BROWSER_SCRIPT="$HOME/.local/bin/jibundev_browser_open.sh"  # 以前の版が置いたもの
WORK_DIR="$HOME/work"
BASHRC="$HOME/.bashrc"
MARK_BEGIN="# >>> jibundev >>>"
MARK_END="# <<< jibundev <<<"

{
  echo "$BASENAME: repo:         $REPO_DIR"
  echo "$BASENAME: constitution: $CLAUDE_MD (adds: $IMPORT_LINE)"
  echo "$BASENAME: send-ok list: $SEND_OK (created if missing; adds: $SEND_OK_LINE)"
  echo "$BASENAME: tools:        $TOOLS_DIR (added to PATH)"
  echo "$BASENAME: browser:      $BROWSER_SCRIPT"
  echo "$BASENAME: bashrc:       $BASHRC (block between jibundev markers)"
  echo "$BASENAME: work dir:     $WORK_DIR"
  echo "$BASENAME: parts:        $HOMES_DIR/{llint,ghost,platon} (from github.com/takamitsu-ishioka)"
  echo "$BASENAME: PLATON skill: $PLATON_SKILL (link)"
  echo "$BASENAME: JibunNet skill: $JIBUNNET_SKILL (link)"
  echo "$BASENAME: start check:  $SETTINGS (adds one SessionStart hook)"
  echo "$BASENAME: dialogue log: $SETTINGS (adds PreCompact and SessionEnd hooks; saves to ~/_dialogue_log/)"
  $DRY_RUN && echo "$BASENAME: (dry-run: nothing will be changed)"
} >&2

log() { echo "$(date '+%F %T') $*" >&2; }
run() { if $DRY_RUN; then echo "  would run: $*" >&2; else "$@"; fi; }

# 1. 基本ツール
missing=()
for c in git make curl; do command -v "$c" >/dev/null || missing+=("$c"); done
if [ "${#missing[@]}" -gt 0 ]; then
  log "1/9 installing: ${missing[*]}"
  run sudo apt-get update -qq
  run sudo apt-get install -y -qq "${missing[@]}" ca-certificates
else
  log "1/9 basic tools: ok"
fi

# 2. Claude Code（公式のインストーラー。再配布はしない）
export PATH="$HOME/.local/bin:$PATH"
if command -v claude >/dev/null; then
  log "2/9 Claude Code: ok ($(claude --version 2>/dev/null | head -1))"
else
  log "2/9 installing Claude Code (official installer)"
  if $DRY_RUN; then echo "  would run: curl -fsSL https://claude.ai/install.sh | bash" >&2
  else curl -fsSL https://claude.ai/install.sh | bash; fi
fi

# 3. 憲法の読み込み
if [ -f "$MINE/constitution.tsv" ]; then
  log "3/9 your own constitution: taking in the author's changes"
  # 取り込めなくても、構築は止めない。始めるときの確認（constitution_check.sh）が知らせる
  run "$REPO_DIR/constitution/constitution_mine_update.sh" "$REPO_DIR/constitution" || log "3/9 not taken in; your constitution is unchanged"
  # 読み込みの行が作者の憲法のままなら、利用者の憲法に替える
  [ ! -f "$CLAUDE_MD" ] || run "$REPO_DIR/constitution/constitution_mine_init.sh" "$REPO_DIR/constitution" "$CLAUDE_MD" || true
fi
if [ -f "$CLAUDE_MD" ] && grep -qxF "$IMPORT_LINE" "$CLAUDE_MD"; then
  log "3/9 constitution: ok"
else
  log "3/9 adding the constitution to $CLAUDE_MD"
  if ! $DRY_RUN; then
    mkdir -p "$(dirname "$CLAUDE_MD")"
    if [ ! -f "$CLAUDE_MD" ]; then
      printf '# Write your own rules below. The next line loads the JibunDev constitution.\n\n' > "$CLAUDE_MD"
    fi
    printf '%s\n' "$IMPORT_LINE" >> "$CLAUDE_MD"
  fi
fi
if [ -f "$SEND_OK" ]; then
  log "3/9 send-ok list: ok (kept as is)"
else
  log "3/9 creating $SEND_OK"
  if ! $DRY_RUN; then
    mkdir -p "$(dirname "$SEND_OK")"
    cat > "$SEND_OK" <<'S'
# 許可なしで送ってよいもの

ユーザーが「許可なしで AI の会社に送ってよい」と決めたものを、ユーザーの言葉のまま、日付と一緒に書き足す（JibunDev 憲法 六）。
ここに無いものは、送る前に許可を求める。

S
  fi
fi
if [ -f "$CLAUDE_MD" ] && grep -qxF "$SEND_OK_LINE" "$CLAUDE_MD"; then
  log "3/9 send-ok list loaded: ok"
else
  log "3/9 adding the send-ok list to $CLAUDE_MD"
  $DRY_RUN || printf '%s\n' "$SEND_OK_LINE" >> "$CLAUDE_MD"
fi

# 4. 標準の道具・ブラウザ・案内（~/.bashrc の jibundev の印の間を、毎回書き直す）
if ! $DRY_RUN; then
  rm -f "$OLD_BROWSER_SCRIPT"
  touch "$BASHRC"
  # 印の間を消してから書き直す（以前の版の中身を残さない）
  sed -i "/^$MARK_BEGIN\$/,/^$MARK_END\$/d" "$BASHRC"
  cat >> "$BASHRC" <<B
$MARK_BEGIN
export PATH="$TOOLS_DIR:\$HOME/.local/bin:\$PATH"
export BROWSER="$BROWSER_SCRIPT"
case \$- in *i*) echo "JibunDev: To start Claude Code, type  claude_launch.sh today  (help: claude_launch.sh --help)"; echo "  Talk to it in any language. Don't give orders, ask for advice. Better still, just say what troubles you."; echo "  New tab: click the small arrow next to + and choose JibunDev (+ alone may open Windows PowerShell, which cannot run these tools)." ;; esac
[ ! -f "$REPO_DIR/linux/job_suspended_explain.bash" ] || . "$REPO_DIR/linux/job_suspended_explain.bash"
$MARK_END
B
fi
log "4/9 tools, browser and PATH: ok"

# 5. 作業用フォルダー
run mkdir -p "$WORK_DIR"
log "5/9 work dir: ok"


# 6. Linux の自動更新を止める
#    自動更新は、確かめた環境と動いている環境を知らないうちに別物にする。
#    実例: 2026-12-10 に systemd の自動更新が WSLInterop を消し、同じ PC の別の環境の Windows 連携まで壊した。
for t in apt-daily.timer apt-daily-upgrade.timer; do
  if systemctl is-enabled "$t" >/dev/null 2>&1 || systemctl is-active "$t" >/dev/null 2>&1; then
    log "6/9 stopping $t"
    run sudo systemctl disable --now "$t"
  fi
done
if dpkg-query -W -f '${Status}' unattended-upgrades 2>/dev/null | grep -q 'install ok installed'; then
  log "6/9 removing unattended-upgrades"
  run sudo apt-get remove -y -qq unattended-upgrades
fi
log "6/9 automatic Linux updates: off"

# 7. LLint・Ghost・PLATON。別のソフトウェアなので、それぞれ別のフォルダーに、それぞれのリポジトリのまま置く
get_part() {  # <名前> <このファイルがあれば本物とみなす>
  local dir="$HOMES_DIR/$1" url="https://github.com/takamitsu-ishioka/$1.git"
  if [ ! -e "$dir" ]; then
    log "7/9 getting $1"
    run git clone -q --depth 1 "$url" "$dir" || log "7/9 $1: could not get it. JibunDev works without it. Next: make -C $REPO_DIR build"
  elif [ -f "$dir/$2" ] && [ -d "$dir/.git" ]; then
    # 利用者が直したところは残す。取り込めないときは、今のまま使う
    run "$TOOLS_DIR/git_repo_update.sh" "$dir" || log "7/9 $1: could not update it; using it as it is"
    log "7/9 $1: ok"
  else
    log "7/9 $1: $dir is something else; left as it is"
  fi
}
get_part llint bin/llint_review.sh
get_part ghost bin/ghost_ask.sh      # 置くだけ。LAN に公開する道具（ghost-initialize など）は動かさない
get_part platon SKILL.md
# PLATON は Claude Code のスキルとしてつなぐ（「PLATON 化して」で使える）。同じ名前のものがあれば触らない
if [ -L "$PLATON_SKILL" ] || [ -e "$PLATON_SKILL" ]; then log "7/9 PLATON skill: ok (kept as is)"
elif [ -f "$HOMES_DIR/platon/SKILL.md" ] || $DRY_RUN; then
  run mkdir -p "$(dirname "$PLATON_SKILL")"; run ln -s "$HOMES_DIR/platon" "$PLATON_SKILL"; log "7/9 PLATON skill: linked"
fi
# JibunNet は、このリポジトリの中のスキル。同じ名前のものがあれば触らない
if [ -L "$JIBUNNET_SKILL" ] || [ -e "$JIBUNNET_SKILL" ]; then log "7/9 JibunNet skill: ok (kept as is)"
else run mkdir -p "$(dirname "$JIBUNNET_SKILL")"; run ln -s "$REPO_DIR/skills/jibunnet" "$JIBUNNET_SKILL"; log "7/9 JibunNet skill: linked"; fi

# 8. 会話を始めるときに憲法を確かめる。<repo> が $HOME の下なら $HOME で書く（利用者の名前を設定に書かないため）
in_home() { case "$1" in "$HOME"/*) printf '$HOME/%s' "${1#"$HOME"/}" ;; *) printf '%s' "$1" ;; esac; }
C="$(in_home "$REPO_DIR")/constitution"
if run "$REPO_DIR/linux/claude_start_hook_add.sh" "$SETTINGS" "\"$C/constitution_check.sh\" \"$C\" hook"; then log "8/9 start check: ok"
else log "8/9 start check: not added. JibunDev works without it"; fi
#    何が新しくなったかを聞かれたとき、どの版からの変更かを Claude が知っているようにする
R="$(in_home "$REPO_DIR")"
if run "$REPO_DIR/linux/claude_start_hook_add.sh" "$SETTINGS" "\"$R/linux/jibundev_version_tell.sh\" \"$R\""; then log "8/9 version: ok"
else log "8/9 version: not added. JibunDev works without it"; fi
#    LifeLog(本人の探索の木)の今の状態と書き足し方を、Claude に知らせる。記録は利用者のもので、~/_life_log/ に置く
if run "$REPO_DIR/linux/claude_start_hook_add.sh" "$SETTINGS" "\"$R/bin/life_log_tell.sh\" \"\$HOME/_life_log/life_log.jsonl\""; then log "8/9 life log: ok"
else log "8/9 life log: not added. JibunDev works without it"; fi

# 9. 会話を詰め直す直前と閉じるときに、対話ログの原本を ~/_dialogue_log/ に保存する
S="\"$(in_home "$REPO_DIR")/bin/claude_session_save_hook.sh\""
if run "$REPO_DIR/linux/claude_hook_add.sh" "$SETTINGS" PreCompact 60 "$S" && run "$REPO_DIR/linux/claude_hook_add.sh" "$SETTINGS" SessionEnd 60 "$S"
then log "9/9 dialogue log: ok"
else log "9/9 dialogue log: not added. JibunDev works without it"; fi

echo "$BASENAME: done. Next: run 'make -C $REPO_DIR check'" >&2
