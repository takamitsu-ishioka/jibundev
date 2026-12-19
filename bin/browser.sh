#!/bin/bash
# URL やファイルを、Windows の「既定のブラウザー」で開く（WSL の中から使う）。
# URL は rundll32 の url.dll,FileProtocolHandler で開く（explorer.exe は & を含む URL を正しく開けない）。
# ファイルは explorer.exe に Windows のパス（\\wsl.localhost\...）で渡す。FileProtocolHandler は、WSL の中のファイルを、
# file:// の URL でもパスでも、何も言わずに開かない（2026-12-19 に確かめた）。開くのは、その種類のファイルに割り当てられたアプリ。
# 同じ渡し方で .exe や .cmd を渡すと実行してしまうので、ファイルは html・pdf・画像・txt だけを受け付ける。
# Windows に頼むだけで、本当に画面に出たかは分からない。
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

if [[ "$url" != *://* ]] && [ -e "$url" ]; then
  case "${url,,}" in
    *.html|*.htm|*.pdf|*.svg|*.png|*.jpg|*.jpeg|*.gif|*.webp|*.txt) ;;
    *) usage "Not a page, an image, or a text file: $url"; exit 1 ;;
  esac
  path="$(wslpath -w "$(realpath "$url")")"
  EXPLORER="$(command -v explorer.exe || true)"
  if [ -z "$EXPLORER" ] && [ -x /mnt/c/Windows/explorer.exe ]; then EXPLORER=/mnt/c/Windows/explorer.exe; fi
  if [ -z "$EXPLORER" ]; then
    echo "$BASENAME: explorer.exe が見つかりません（WSL から Windows のコマンドを呼べない設定かもしれません）。" >&2
    echo "$BASENAME: 次に: wsl_interop_fix.sh check" >&2
    exit 1
  fi
  # explorer.exe は、開けたときも 0 以外を返すので、exit code は見ない
  (cd /mnt/c 2>/dev/null || true; "$EXPLORER" "$path" || true)
  echo "$BASENAME: 開くよう Windows に頼みました: $path" >&2
  echo "$BASENAME: 次に: 画面に出なければ、上のパスをコピーして、ブラウザーのアドレス欄に貼ってください。" >&2
  exit 0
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
echo "$BASENAME: 開くよう Windows に頼みました: $url" >&2
echo "$BASENAME: 次に: ブラウザーに表示されなければ、上の URL をコピーしてブラウザーに貼ってください。" >&2
