#!/bin/bash
# JibunDev の Linux 側が構築済みかを検査する（何も変更しない）。
# すべて満たせば exit 0、どれか欠ければ exit 1。結果は stdout に TSV（項目、結果）。
set -uo pipefail

BASENAME="$(basename "$0")"
if [ "$#" -ne 1 ]; then
  {
    echo "$BASENAME: Wrong number of arguments"
    echo "usage: $BASENAME <repo_dir>"
    echo "example: $BASENAME ~/jibundev"
    echo
    awk 'NR>1 && /^#/{sub(/^# ?/,""); print; next} NR>1{exit}' "$0"
  } >&2
  exit 1
fi
REPO_DIR="$(cd "$1" && pwd)"
export PATH="$REPO_DIR/bin:$HOME/.local/bin:$PATH"
fail=0
item() { if eval "$2" >/dev/null 2>&1; then printf '%s\tok\n' "$1"; else printf '%s\tNG\n' "$1"; fail=1; fi; }

# 無くても JibunDev は使えるもの。欠けていても exit code は変えない
optional() { if eval "$2" >/dev/null 2>&1; then printf '%s\tok\n' "$1"; else printf '%s\tNG (optional)\n' "$1"; fi; }

item git            'command -v git'
item make           'command -v make'
item claude         'command -v claude'
CONSTITUTION="$REPO_DIR/constitution/CLAUDE.md"; [ ! -f "$REPO_DIR/constitution/_mine/constitution.tsv" ] || CONSTITUTION="$REPO_DIR/constitution/_mine/CLAUDE.md"   # 利用者の憲法があれば、そちら
item constitution   'grep -qxF "@$CONSTITUTION" "$HOME/.claude/CLAUDE.md"'
item send_ok        '[ -f "$HOME/.claude/jibundev_send_ok.md" ] && grep -qxF "@$HOME/.claude/jibundev_send_ok.md" "$HOME/.claude/CLAUDE.md"'
item precedents     'ls "$REPO_DIR"/precedents/[0-9]*.md'
item tools_readme   '[ -f "$REPO_DIR/bin/README.md" ]'
# 道具ごとの検査: .sh は実行できて文法が正しく、PATH から見つかる。.py は実行許可が無く、文法が正しい
for f in "$REPO_DIR"/bin/*.sh; do
  n="$(basename "$f")"
  item "tool:$n" "[ -x '$f' ] && bash -n '$f' && [ \"\$(command -v '$n')\" = '$f' ]"
done
for f in "$REPO_DIR"/bin/*.py; do
  n="$(basename "$f")"
  item "tool:$n" "[ ! -x '$f' ] && python3 -I -c 'import sys; compile(open(sys.argv[1], encoding=\"utf-8\").read(), sys.argv[1], \"exec\")' '$f'"
done
item path           'grep -qF "export PATH=\"$REPO_DIR/bin:" "$HOME/.bashrc"'
item suspended_note 'grep -qF "$REPO_DIR/linux/job_suspended_explain.bash" "$HOME/.bashrc" && bash -n "$REPO_DIR/linux/job_suspended_explain.bash"'
item work_dir       '[ -d "$HOME/work" ]'
item auto_update_off "! systemctl is-enabled apt-daily.timer && ! systemctl is-enabled apt-daily-upgrade.timer && ! dpkg-query -W -f '\${Status}' unattended-upgrades 2>/dev/null | grep -q 'install ok installed'"
item wsl_interop    "\"$REPO_DIR/bin/wsl_interop_fix.sh\" check"
optional llint       '[ -x "$(dirname "$REPO_DIR")/llint/bin/llint_view.sh" ]'
optional ghost       '[ -x "$(dirname "$REPO_DIR")/ghost/bin/ghost_ask.sh" ]'
optional platon      '[ -f "$(dirname "$REPO_DIR")/platon/scripts/build.py" ]'
optional platon_skill '[ -f "$HOME/.claude/skills/platon/SKILL.md" ]'
optional jibunnet_skill '[ -f "$HOME/.claude/skills/jibunnet/SKILL.md" ]'
optional start_check 'grep -qF "constitution/constitution_check.sh" "$HOME/.claude/settings.json"'
optional version_tell 'grep -qF "linux/jibundev_version_tell.sh" "$HOME/.claude/settings.json"'
optional life_log_tell 'grep -qF "bin/life_log_tell.sh" "$HOME/.claude/settings.json"'
optional dialogue_log 'grep -qF "bin/claude_session_save_hook.sh" "$HOME/.claude/settings.json"'

if [ "$fail" -eq 0 ]; then
  echo "$BASENAME: all ok. Next: open a new JibunDev tab (a tab that is already open keeps the old settings), and there: cd ~/work && claude_launch.sh today" >&2
else
  echo "$BASENAME: some items are NG. Next: make -C $REPO_DIR build" >&2
fi
exit "$fail"
