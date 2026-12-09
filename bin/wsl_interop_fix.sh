#!/bin/bash
# WSL から Windows のプログラム（cmd.exe・VS Code・ブラウザー）を動かすための登録（WSLInterop）を確かめ、
# 消えていたら足し直す。WSL を止めないので、開いている端末や Claude Code はそのまま使える。
# 登録は、同じ PC のすべての WSL の環境で共有されている。どれか一つの環境で systemd が更新されると、
# 全部の環境から消えることがある（2026-12-10 に実際に起きた）。どの環境から直してもよい。
# 引数の check は確かめるだけ。apply は、消えていたときだけ足し直す（sudo を使う）。
# 終了コード: 0 正常（または直した）、1 引数の誤り・直せなかった、2 check で消えていた
set -euo pipefail

BASENAME="$(basename "$0")"
BINFMT=/proc/sys/fs/binfmt_misc

usage() {
  {
    echo "$BASENAME: $1"
    echo "usage: $BASENAME <check|apply>"
    echo "example: $BASENAME check"
    echo
    awk 'NR>1 && /^#/{sub(/^# ?/,""); print; next} NR>1{exit}' "$0"
  } >&2
}

[ "$#" -eq 1 ] || { usage "Wrong number of arguments"; exit 1; }
MODE="$1"
case "$MODE" in check|apply) ;; *) usage "Unknown mode: $MODE"; exit 1 ;; esac

registered() {
  local f
  for f in "$BINFMT/WSLInterop" "$BINFMT/WSLInterop-late"; do
    [ -f "$f" ] && head -1 "$f" | grep -qx enabled && return 0
  done
  return 1
}

# Windows のフォルダーの中から動かす（Linux のフォルダーからだと警告が出るため）
windows_runs() { (cd /mnt/c && cmd.exe /c ver >/dev/null 2>&1); }

echo "$BASENAME: registry: $BINFMT (WSLInterop / WSLInterop-late)" >&2

if registered && windows_runs; then
  echo "$BASENAME: ok. Windows programs run from WSL." >&2
  exit 0
fi

if [ "$MODE" = check ]; then
  echo "$BASENAME: NG. Windows programs do not run from WSL. Next: $BASENAME apply" >&2
  exit 2
fi

if ! registered; then
  echo "$BASENAME: registering WSLInterop (sudo)" >&2
  sudo sh -c "echo :WSLInterop:M::MZ::/init:PF > $BINFMT/register"
fi

if windows_runs; then
  echo "$BASENAME: fixed. Windows programs run from WSL again." >&2
  exit 0
fi
echo "$BASENAME: still not working. Next: run 'wsl --shutdown' in Windows (this stops every WSL environment), then open the terminal again." >&2
exit 1
