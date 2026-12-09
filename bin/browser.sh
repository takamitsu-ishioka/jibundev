#!/bin/bash
# URL やファイルを、Windows の「既定のブラウザー」で開く（WSL の中から使う）。
# ファイルのパスを渡すと、Windows から見える file:// の URL に直して開く。
# explorer.exe は & を含む URL を正しく開けないので、rundll32 の url.dll,FileProtocolHandler を使う。
set -euo pipefail

BASENAME="$(basename "$0")"

usage() {
  {
    echo "$BASENAME: $1"
    echo "usage: $BASENAME <url_or_file>"
    echo "example: $BASENAME https://example.com"
    echo "example: $BASENAME ~/work/report.html"
    echo
    awk 'NR>1 && /^#/{sub(/^# ?/,""); print; next} NR>1{exit}' "$0"
  } >&2
}

if [ "$#" -ne 1 ]; then
  usage "Wrong number of arguments"
  exit 1
fi

url="$1"

# Windows のブラウザーは /home/... のような Linux のパスを読めない。
# wslpath -m は //wsl.localhost/<環境名>/... を返すので、先頭に file: を付ける
if [[ "$url" != *://* ]] && [ -e "$url" ]; then
  url="file:$(wslpath -m "$(realpath "$url")")"
fi

RUNDLL32="$(command -v rundll32.exe || true)"
if [ -z "$RUNDLL32" ] && [ -x /mnt/c/Windows/System32/rundll32.exe ]; then
  RUNDLL32=/mnt/c/Windows/System32/rundll32.exe
fi
if [ -z "$RUNDLL32" ]; then
  echo "$BASENAME: rundll32.exe が見つかりません（WSL から Windows のコマンドを呼べない設定かもしれません）。" >&2
  echo "$BASENAME: 次に: 表示された URL をコピーして、ブラウザーに貼ってください: $url" >&2
  exit 1
fi

(cd /mnt/c 2>/dev/null || true; "$RUNDLL32" url.dll,FileProtocolHandler "$url")
echo "$BASENAME: 開きました: $url" >&2
echo "$BASENAME: 次に: ブラウザーに表示されなければ、上の URL をコピーしてブラウザーに貼ってください。" >&2
