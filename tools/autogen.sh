#!/bin/bash
# 穿搭本・自動補圖。由 launchd 每天跑一次（com.tunglinli.outfit-regen）。
# agy 的圖片生成配額是週期性硬帽，這支程式每天去敲一次，配額一回來就立刻用掉，
# 不用等人想起來。全部生完之後會自我停用（移除 launchd job）。
#
# 順序＝優先權。已經買到手、現在就穿得到的穿搭排最前面；待買品項的單品圖排最後。
# 停用：launchctl bootout gui/$(id -u)/com.tunglinli.outfit-regen
# 日誌：~/Library/Logs/outfit-regen.log
set -u
D="$(cd "$(dirname "$0")" && pwd)"
R="$(cd "$D/.." && pwd)"
MARK="$D/.generated"; mkdir -p "$MARK"
LOG="$HOME/Library/Logs/outfit-regen.log"
say () { echo "[$(date '+%Y-%m-%d %H:%M')] $*" >> "$LOG"; }

ALL="t u v w r s sorel"

REF="$R/photos/outfits/n-off.jpg"
BASE="看 ref.jpg。畫同一個男生、同樣畫風：粗黑線條卡通插畫、純白背景、全身正面站姿、表情平靜、頭身比例、臉型、肩寬、人在畫面中的位置和大小都跟 ref.jpg 一模一樣（大頭、全身約四個頭高，不要畫成寫實比例）、頭髮往上抓的短油頭兩側漸層推高。正方形構圖。左手腕黑色運動手錶。畫面中不要出現任何文字、印章、落款或英文字母。No extra English words on tools, signs, props, or background。把衣服換成："
SHOE="看 ref.jpg。畫同樣風格的鞋子平面插畫：單隻鞋的正側面、鞋頭朝左、純白背景、細黑線條勾邊、平塗色塊、沒有人、沒有陰影。畫面中不要出現任何文字、印章、落款或英文字母。No extra English words on tools, signs, props, or background。要畫的鞋子："
TMP="$(mktemp -d)"; CHANGED=0

gen () { # $1=代號 $2=ref $3=prompt $4=目的檔 $5=縮到幾 px
  [ -f "$MARK/$1" ] && return 0
  if "$D/gen_ref.sh" -r "$2" -o "$TMP/$1.jpg" -p "$3" >> "$LOG" 2>&1 && [ -s "$TMP/$1.jpg" ]; then
    cp "$TMP/$1.jpg" "$4" && sips -Z "$5" "$4" >/dev/null 2>&1
    touch "$MARK/$1"; CHANGED=1; say "生成成功 $1 -> $4"
  else
    say "生成失敗 $1（多半是 agy 配額 429，明天再試）"
  fi
}

# agy 說配額約 2026-12-21 才重置（12/15 回報還要 132 小時）。在那之前每敲一次都會白燒 ~20K token 的訂閱額度，所以先擋住。
NOT_BEFORE=20261221
[ "$(date +%Y%m%d)" -lt "$NOT_BEFORE" ] && exit 0

say "=== 開始 ==="

# --- 第一優先：已經買到手的衣服，新排的四套穿搭 ---
gen t "$REF" "$BASE黑色粗織羊毛拉鍊針織外套，高立領，拉鍊只拉到胸口一半、上半敞開成 V；裡面白色 T 恤露出來；墨黑色錐形長褲；白色德訓鞋。" "$R/photos/outfits/t.jpg" 900
gen u "$REF" "$BASE黑色粗織羊毛拉鍊針織外套，拉鍊完全拉開；裡面白色 T 恤，下襬蓋過褲頭；卡其色長褲，褲腳反摺一折露出腳踝；黑色帆布鞋白鞋底。" "$R/photos/outfits/u.jpg" 900
gen v "$REF" "$BASE深藍色 T 恤，下襬蓋過褲頭不紮；外面套一件灰色立領襯衫外套，完全敞開不扣；墨黑色錐形長褲，褲腳自然落在鞋面上；白色德訓鞋。" "$R/photos/outfits/v.jpg" 900
gen w "$REF" "$BASE黑色粗織羊毛拉鍊針織外套，拉鍊拉到一半；裡面米色 T 恤；藍色牛仔直筒褲，褲腳反摺一折露出腳踝；黑色帆布鞋白鞋底。" "$R/photos/outfits/w.jpg" 900

# --- 第二優先：舊角色版本、畫風對不上的兩張 ---
gen r "$REF" "$BASE軍綠色 MA-1 飛行外套，拉鍊拉開，袖子上有一個拉鍊筆袋；裡面白色 T 恤；黑色窄版長褲褲腳反摺；黑色帆布鞋白鞋底。" "$R/photos/outfits/r.jpg" 900
gen s "$REF" "$BASE深藍配白色大格紋法蘭絨襯衫當外套，完全敞開不扣，袖口捲兩折；裡面白色 T 恤；黑色窄版長褲褲腳反摺；黑色帆布鞋白鞋底。" "$R/photos/outfits/s.jpg" 900

# --- 最後：還沒買的雪靴（雪地相關的東西不急） ---
gen sorel "$R/photos/items-gen/sh-keen.jpg" "$SHOE黑色雪靴：下半是一體成型的黑色橡膠殼包到腳背，上半是黑色磨砂皮靴筒到小腿一半，靴口一圈米白色毛絨，前面四對金屬鞋眼加鞋帶，厚橡膠大底。" "$R/photos/items-gen/sh-sorel-caribou.jpg" 600
rm -rf "$TMP"

if [ "$CHANGED" = "1" ]; then
  # 把這一輪生出來的圖接回 JSON：新穿搭接 outfits.json，雪靴接 shopping.json
  DONE=""
  for k in $ALL; do [ -f "$MARK/$k" ] && DONE="$DONE $k"; done
  /usr/bin/python3 -I - "$R" "$DONE" <<'PY' >> "$LOG" 2>&1
import json, io, os, sys
root, done = sys.argv[1], set(sys.argv[2].split())

op = os.path.join(root, 'data/outfits.json')
d = json.load(io.open(op, encoding='utf-8'))
n = 0
for o in d['outfits']:
    if o['id'] in done and not o.get('photo'):
        o['photo'] = 'photos/outfits/%s.jpg' % o['id']
        n += 1
if n:
    io.open(op, 'w', encoding='utf-8').write(json.dumps(d, ensure_ascii=False, indent=2) + '\n')
print('outfits.json 接上 %d 張插畫' % n)

if 'sorel' in done:
    sp = os.path.join(root, 'data/shopping.json')
    s = json.load(io.open(sp, encoding='utf-8'))
    for pl in s['plans']:
        for it in pl['items']:
            if 'Sorel' in it['name']:
                it['photo'] = 'photos/items-gen/sh-sorel-caribou.jpg'
    io.open(sp, 'w', encoding='utf-8').write(json.dumps(s, ensure_ascii=False, indent=2) + '\n')
    print('已把雪靴縮圖接上 shopping.json')
PY
  V=$(sed -n '2p' "$R/index.html" | sed -E 's/.*data-v="([0-9]+)".*/\1/')
  sed -i '' "2s/data-v=\"$V\"/data-v=\"$((V+1))\"/" "$R/index.html"
  cd "$R" && git add photos data/outfits.json data/shopping.json index.html && \
    git commit -q -m "自動補圖：agy 配額回來後補上缺的插畫

這筆是 tools/autogen.sh 由 launchd 自動產生的，圖還沒有人看過。

Co-Authored-By: Claude Opus 5 <noreply@anthropic.com>" && \
    git push -q origin main && say "已 commit 並 push，data-v=$((V+1))"
  osascript -e 'display notification "缺的插畫生出來了，已經上線，記得看一下畫面對不對" with title "穿搭本自動補圖"' 2>/dev/null
fi

LEFT=0
for k in $ALL; do [ -f "$MARK/$k" ] || LEFT=$((LEFT+1)); done
if [ "$LEFT" = "0" ]; then
  say "全部完成，自我停用 launchd job"
  osascript -e 'display notification "缺的圖都補完了，排程已自動關閉" with title "穿搭本自動補圖"' 2>/dev/null
  launchctl bootout "gui/$(id -u)/com.tunglinli.outfit-regen" 2>/dev/null
  rm -f "$HOME/Library/LaunchAgents/com.tunglinli.outfit-regen.plist"
else
  say "還剩 $LEFT 張，明天同一時間再試"
fi
say "=== 結束 ==="
