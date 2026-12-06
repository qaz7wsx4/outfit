#!/bin/bash
# 2026-12-07 留下的補圖腳本：還缺 r、s 兩張穿搭圖與 Sorel 雪靴單品圖。
# agy 圖片生成配額 2026-12-14 之後才會重置，在那之前跑一定回 429。
# 🔴 一次只跑一個生圖工作，兩個並行會互相偷 brain 資料夾裡的產物。
set -u
D="$(cd "$(dirname "$0")" && pwd)"            # tools/
R="$(cd "$D/.." && pwd)"                      # 專案根目錄
REF="$R/photos/outfits/n-off.jpg"
BASE="看 ref.jpg。畫同一個男生、同樣畫風：粗黑線條卡通插畫、純白背景、全身正面站姿、表情平靜、頭身比正常偏高瘦、頭髮往上抓的短油頭兩側漸層推高。正方形構圖。左手腕黑色運動手錶。畫面中不要出現任何文字、印章、落款或英文字母。No extra English words on tools, signs, props, or background。把衣服換成："
SHOE="看 ref.jpg。畫同樣風格的鞋子平面插畫：單隻鞋的正側面、鞋頭朝左、純白背景、細黑線條勾邊、平塗色塊、沒有人、沒有陰影。畫面中不要出現任何文字、印章、落款或英文字母。No extra English words on tools, signs, props, or background。要畫的鞋子："
TMP="$(mktemp -d)"
gen () { # $1=暫存名 $2=ref $3=prompt $4=最後要蓋掉的檔案 $5=縮到幾 px
  "$D/gen_ref.sh" -r "$2" -o "$TMP/$1.jpg" -p "$3" || { echo "SKIP $1"; return 1; }
  cp "$TMP/$1.jpg" "$4" && sips -Z "$5" "$4" >/dev/null && echo "UPDATED $4"
}
gen r "$REF" "$BASE軍綠色 MA-1 飛行外套，拉鍊拉開，袖子上有一個拉鍊筆袋；裡面白色 T 恤；黑色窄版長褲褲腳反摺；黑色帆布鞋白鞋底。" "$R/photos/outfits/r.jpg" 900
gen s "$REF" "$BASE深藍配白色大格紋法蘭絨襯衫當外套，完全敞開不扣，袖口捲兩折；裡面白色 T 恤；黑色窄版長褲褲腳反摺；黑色帆布鞋白鞋底。" "$R/photos/outfits/s.jpg" 900
gen sorel "$R/photos/items-gen/sh-keen.jpg" "$SHOE黑色雪靴：下半是一體成型的黑色橡膠殼包到腳背，上半是黑色磨砂皮靴筒到小腿一半，靴口一圈米白色毛絨，前面四對金屬鞋眼加鞋帶，厚橡膠大底。" "$R/photos/items-gen/sh-sorel-caribou.jpg" 600
echo "跑完記得：①把生成的圖看過 ②shopping.json 的 Sorel 那列加 photo 欄位 ③index.html 的 data-v 加一"
