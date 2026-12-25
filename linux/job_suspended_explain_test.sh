#!/bin/bash
# job_suspended_explain.bash の試験。本物の端末の動き（pty）で Ctrl+Z を押す。自分の ~/.bashrc は使わない。
# exit code: 0 = 全部通った、1 = 落ちたものがある、2 = 引数の誤り。
set -uo pipefail
BASENAME="$(basename "$0")"; DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
if [ "$#" -ne 0 ]; then echo "$BASENAME: no arguments" >&2; echo "usage: $BASENAME" >&2; exit 2; fi
W="$(mktemp -d)"; trap 'rm -r -- "$W"' EXIT
if python3 -I "$DIR/job_suspended_explain_test.py" "$DIR/job_suspended_explain.bash" "$W"; then echo "$BASENAME: all ok. Next: nothing." >&2
else echo "$BASENAME: something failed. Next: read the FAIL lines above." >&2; exit 1; fi
