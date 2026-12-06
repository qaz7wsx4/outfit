#!/bin/bash
# 穿搭本・自動補圖。由 launchd 每天跑一次（com.tunglinli.outfit-regen）。
# agy 的圖片生成配額是週期性硬帽，這支程式每天去敲一次，配額一回來就立刻用掉，
# 不用等人想起來。三張都生完之後會自我停用（移除 launchd job）。
#
# 停用：launchctl bootout gui/$(id -u)/com.tunglinli.outfit-regen
# 日誌：~/Library/Logs/outfit-regen.log
set -u
D="$(cd "$(dirname "$0")" && pwd)"
R="$(cd "$D/.." && pwd)"
MARK="$D/.generated"; mkdir -p "$MARK"
LOG="$HOME/Library/Logs/outfit-regen.log"
say () { echo "[$(date '+%Y-%m-%d %H:%M')] $*" >> "$LOG"; }

REF="$R/photos/outfits/n-off.jpg"
BASE="看 ref.jpg。畫同一個男生、同樣畫風：粗黑線條卡通插畫、純白背景、全身正面站姿、表情平靜、頭身比正常偏高瘦、頭髮往上抓的短油頭兩側漸層推高。正方形構圖。左手腕黑色運動手錶。畫面中不要出現任何文字、印章、落款或英文字母。No extra English words on tools, signs, props, or background。把衣服換成："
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

# agy 說配額約 2026-12-14 才重置。在那之前每敲一次都會白燒 ~20K token 的訂閱額度，所以先擋住。
NOT_BEFORE=20261214
[ "$(date +%Y%m%d)" -lt "$NOT_BEFORE" ] && exit 0

say "=== 開始 ==="
gen r "$REF" "$BASE軍綠色 MA-1 飛行外套，拉鍊拉開，袖子上有一個拉鍊筆袋；裡面白色 T 恤；黑色窄版長褲褲腳反摺；黑色帆布鞋白鞋底。" "$R/photos/outfits/r.jpg" 900
gen s "$REF" "$BASE深藍配白色大格紋法蘭絨襯衫當外套，完全敞開不扣，袖口捲兩折；裡面白色 T 恤；黑色窄版長褲褲腳反摺；黑色帆布鞋白鞋底。" "$R/photos/outfits/s.jpg" 900
gen sorel "$R/photos/items-gen/sh-keen.jpg" "$SHOE黑色雪靴：下半是一體成型的黑色橡膠殼包到腳背，上半是黑色磨砂皮靴筒到小腿一半，靴口一圈米白色毛絨，前面四對金屬鞋眼加鞋帶，厚橡膠大底。" "$R/photos/items-gen/sh-sorel-caribou.jpg" 600
rm -rf "$TMP"

if [ "$CHANGED" = "1" ]; then
  if [ -f "$MARK/sorel" ]; then
    /usr/bin/python3 -I - "$R/data/shopping.json" <<'PY' >> "$LOG" 2>&1
import json, io, sys
p = sys.argv[1]
d = json.load(io.open(p, encoding='utf-8'))
for pl in d['plans']:
    for it in pl['items']:
        if 'Sorel' in it['name']:
            it['photo'] = 'photos/items-gen/sh-sorel-caribou.jpg'
json.dump(d, io.open(p, 'w', encoding='utf-8'), ensure_ascii=False, indent=2)
print('已把雪靴縮圖接上 shopping.json')
PY
  fi
  V=$(sed -n '2p' "$R/index.html" | sed -E 's/.*data-v="([0-9]+)".*/\1/')
  sed -i '' "2s/data-v=\"$V\"/data-v=\"$((V+1))\"/" "$R/index.html"
  cd "$R" && git add photos data/shopping.json index.html && \
    git commit -q -m "自動補圖：agy 配額回來後補上缺的插畫

這筆是 tools/autogen.sh 由 launchd 自動產生的，圖還沒有人看過。

Co-Authored-By: Claude Opus 5 <noreply@anthropic.com>" && \
    git push -q origin main && say "已 commit 並 push，data-v=$((V+1))"
  osascript -e 'display notification "缺的插畫生出來了，已經上線，記得看一下畫面對不對" with title "穿搭本自動補圖"' 2>/dev/null
fi

if [ -f "$MARK/r" ] && [ -f "$MARK/s" ] && [ -f "$MARK/sorel" ]; then
  say "三張都完成，自我停用 launchd job"
  osascript -e 'display notification "三張圖都補完了，排程已自動關閉" with title "穿搭本自動補圖"' 2>/dev/null
  launchctl bootout "gui/$(id -u)/com.tunglinli.outfit-regen" 2>/dev/null
  rm -f "$HOME/Library/LaunchAgents/com.tunglinli.outfit-regen.plist"
fi
say "=== 結束 ==="
