#!/bin/bash
# Windows 側の VS Code で、ファイルやフォルダーを開く（WSL の中から使う）。
# 引数はそのまま VS Code に渡す。引数なしなら VS Code だけを起動する。
# VS Code は、今の Windows ユーザーの場所と、全員用の場所（Program Files）の順に探す。
set -euo pipefail

BASENAME="$(basename "$0")"

case "${1:-}" in
  -h|--help)
    {
      echo "usage: $BASENAME [file_or_dir ...]"
      echo "example: $BASENAME ~/work/memo.md"
      echo
      awk 'NR>1 && /^#/{sub(/^# ?/,""); print; next} NR>1{exit}' "$0"
    } >&2
    exit 0
    ;;
esac

# Windows の環境変数（%LOCALAPPDATA% など）を WSL のパスにして返す。取れなければ空
win_env_path() {
  local value
  value="$(cd /mnt/c 2>/dev/null; cmd.exe /c "echo %$1%" 2>/dev/null | tr -d '\r')" || return 0
  [ -n "$value" ] && [ "$value" != "%$1%" ] && wslpath -u "$value" 2>/dev/null || true
}

find_code() {
  if command -v code >/dev/null 2>&1; then
    command -v code
    return
  fi
  local local_app_data program_files f
  local_app_data="$(win_env_path LOCALAPPDATA)"
  program_files="$(win_env_path ProgramFiles)"
  for f in \
    "$local_app_data/Programs/Microsoft VS Code/bin/code" \
    "$program_files/Microsoft VS Code/bin/code"; do
    if [ -x "$f" ]; then
      echo "$f"
      return
    fi
  done
}

CODE_BIN="$(find_code)"
if [ -z "$CODE_BIN" ]; then
  echo "$BASENAME: VS Code が見つかりません。" >&2
  echo "$BASENAME: 次に: https://code.visualstudio.com/ から Windows 版を入れて、もう一度実行してください。" >&2
  exit 1
fi

exec "$CODE_BIN" "$@"
