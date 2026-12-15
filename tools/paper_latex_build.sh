#!/bin/bash
# 論文の原稿（paper/draft.md）を、情報処理学会の論文誌の LaTeX スタイルで組み、PDF にする。
# スタイル（ipsj.cls・ipsjpref.sty の UTF-8 版）は学会のサイトから取得して STYLE_DIR に置く。リポジトリには入れない。
# 出力: OUT_DIR/paper.tex と OUT_DIR/paper.pdf。PDF のパスを stdout に出す。
# 必要なもの: TeX Live（platex・dvipdfmx、日本語、TikZ）。
set -euo pipefail

BASENAME="$(basename "$0")"
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

usage() {
  {
    echo "$BASENAME: $1"
    echo "usage: $BASENAME <draft_md> <style_dir> <out_dir>"
    echo "example: $BASENAME paper/draft.md paper/_ipsj/UTF8 paper/_build"
    echo
    awk 'NR>1 && /^#/{sub(/^# ?/,""); print; next} NR>1{exit}' "$0"
  } >&2
}

if [ "$#" -ne 3 ]; then usage "Wrong number of arguments"; exit 1; fi
if [ ! -f "$1" ]; then usage "Draft not found: $1"; exit 1; fi
if [ ! -f "$2/ipsj.cls" ]; then usage "ipsj.cls not found in: $2 (download ipsj_v4-1.zip from https://www.ipsj.or.jp/journal/submit/style.html)"; exit 1; fi
for c in platex dvipdfmx; do
  command -v "$c" >/dev/null || { usage "$c not found. Install TeX Live (texlive-lang-japanese)"; exit 1; }
done

python3 -I "$SCRIPT_DIR/paper_latex_build.py" "$1" "$2" "$3" >/dev/null
cd "$3"
for pass in 1 2; do
  if ! platex -interaction=nonstopmode -halt-on-error paper.tex >/dev/null 2>&1; then
    grep -m5 -A3 '^!' paper.log >&2 || true
    echo "$BASENAME: platex failed (pass $pass). Next: read $3/paper.log" >&2
    exit 1
  fi
done
dvipdfmx -q paper.dvi
warnings=$(grep -c 'Warning' paper.log || true)
echo "$(pwd)/paper.pdf"
echo "$BASENAME: OK ($warnings warnings in paper.log). Next: open the PDF and check the layout" >&2
