#!/bin/bash
# agy 生圖 + 參考圖（macOS）。用法：gen_ref.sh -p "<prompt>" -o <out> [-r <ref.jpg>] [-m model] [-t 10m]
set -u
MODEL="gemini-4-hydrogen-medium"; TIMEOUT="10m"; PROMPT=""; OUT=""; REF=""
while getopts "p:o:r:m:t:" opt; do case $opt in
  p) PROMPT="$OPTARG";; o) OUT="$OPTARG";; r) REF="$OPTARG";; m) MODEL="$OPTARG";; t) TIMEOUT="$OPTARG";;
  *) echo "FAIL=bad args"; exit 2;; esac; done
[ -z "$PROMPT" ] && { echo "FAIL=missing -p"; exit 2; }
[ -z "$OUT" ] && { echo "FAIL=missing -o"; exit 2; }
AGY="$(command -v agy || true)"; [ -z "$AGY" ] && [ -x "$HOME/.local/bin/agy" ] && AGY="$HOME/.local/bin/agy"
[ -z "$AGY" ] && { echo "FAIL=NOT_INSTALLED"; exit 3; }
"$AGY" models >/dev/null 2>&1 || { echo "FAIL=NOT_LOGGED_IN"; exit 3; }
WORK="$(mktemp -d "${TMPDIR:-/tmp}/agygen.XXXXXX")"; MARK="$WORK/.start"; touch "$MARK"
REFMD5=""
if [ -n "$REF" ]; then
  cp "$REF" "$WORK/ref.jpg" || { echo "FAIL=ref not found"; exit 2; }
  REFMD5="$(md5 -q "$WORK/ref.jpg")"
fi
START=$(date +%s)
( cd "$WORK" && "$AGY" -p "$PROMPT" --model "$MODEL" --output-format json --print-timeout "$TIMEOUT" ) \
  > "$WORK/out.json" 2> "$WORK/err.log"
RC=$?; ELAPSED=$(( $(date +%s) - START ))
read -r CID STATUS USAGE < <(/usr/bin/python3 -I - "$WORK/out.json" <<'PY'
import json, sys
try: d = json.load(open(sys.argv[1]))
except Exception: print("- PARSE_ERROR -"); sys.exit()
u = d.get("usage", {})
print(d.get("conversation_id","-"), d.get("status","-"),
      f"in={u.get('input_tokens')},out={u.get('output_tokens')},cache={u.get('cache_read_tokens')}")
PY
)
echo "RC=$RC STATUS=$STATUS ELAPSED=${ELAPSED}s USAGE=$USAGE CONVERSATION=$CID WORK=$WORK"
BRAIN="$HOME/.gemini/antigravity-cli/brain"
pick() { # 從候選清單挑出第一個不是參考圖的
  while IFS= read -r f; do
    [ -z "$f" ] && continue
    if [ -n "$REFMD5" ] && [ "$(md5 -q "$f")" = "$REFMD5" ]; then continue; fi
    echo "$f"; return
  done
}
IMG=""
[ "$CID" != "-" ] && [ -d "$BRAIN/$CID" ] && IMG="$(find "$BRAIN/$CID" -maxdepth 2 -type f \( -iname '*.jpg' -o -iname '*.png' -o -iname '*.webp' \) -exec ls -t {} + 2>/dev/null | pick)"
[ -z "$IMG" ] && IMG="$(find "$WORK" -maxdepth 1 -type f \( -iname '*.jpg' -o -iname '*.png' -o -iname '*.webp' \) -exec ls -t {} + 2>/dev/null | pick)"
[ -z "$IMG" ] && IMG="$(find "$BRAIN" -type f -newer "$MARK" \( -iname '*.jpg' -o -iname '*.png' -o -iname '*.webp' \) -exec ls -t {} + 2>/dev/null | pick)"
[ -z "$IMG" ] && { echo "FAIL=no image found (看 $WORK/out.json 與 $WORK/err.log)"; exit 4; }
EXT="${IMG##*.}"
if [ -d "$OUT" ] || [[ "$OUT" == */ ]]; then mkdir -p "$OUT"; DEST="${OUT%/}/$(basename "$IMG")"
else mkdir -p "$(dirname "$OUT")"; case "$OUT" in *.*) DEST="$OUT";; *) DEST="$OUT.$EXT";; esac; fi
cp "$IMG" "$DEST"
echo "SAVED=$(cd "$(dirname "$DEST")" && pwd)/$(basename "$DEST")"
