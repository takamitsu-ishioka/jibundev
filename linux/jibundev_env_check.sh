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
export PATH="$HOME/.local/bin:$PATH"
fail=0
item() { if eval "$2" >/dev/null 2>&1; then printf '%s\tok\n' "$1"; else printf '%s\tNG\n' "$1"; fail=1; fi; }

item git            'command -v git'
item make           'command -v make'
item claude         'command -v claude'
item constitution   'grep -qxF "@$REPO_DIR/constitution/CLAUDE.md" "$HOME/.claude/CLAUDE.md"'
item precedents     'ls "$REPO_DIR"/precedents/[0-9]*.md'
item browser        '[ -x "$REPO_DIR/bin/browser.sh" ]'
item launcher       '[ -x "$REPO_DIR/bin/claude_launch.sh" ]'
item path           'grep -qF "export PATH=\"$REPO_DIR/bin:" "$HOME/.bashrc"'
item work_dir       '[ -d "$HOME/work" ]'

if [ "$fail" -eq 0 ]; then
  echo "$BASENAME: all ok. Next: cd ~/work && claude_launch.sh today" >&2
else
  echo "$BASENAME: some items are NG. Next: make build" >&2
fi
exit "$fail"
