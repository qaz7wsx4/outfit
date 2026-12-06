# 待辦（不在購物清單裡的）

## 角色插畫：6 套「穿外套」版本用錯角色（剩 r、s 兩張）

**狀態**：2026-12-07 已補完 n、o、p、q 四張，**r（MA-1）、s（格紋法蘭絨）卡在 agy 圖片生成配額**
（HTTP 429 RESOURCE_EXHAUSTED，訊息說約 167 小時後重置 → **2026-12-14 之後再跑**）。
三個模型層級 high／medium／low 共用同一個圖片生成後端配額，換層級沒用。

**做法**：用 `photos/outfits/n-off.jpg` 當 reference，腳本 `tools/retry.sh`
（只做 r、s 跟雪靴三張，生完會直接蓋掉專案裡的檔案）。

🔴 **不要同時跑兩個生圖工作**。2026-12-07 踩到：`gen_ref.sh` 找不到自己 conversation
資料夾裡的圖時，會退而求其次抓 brain 底下「比本輪開始時間新」的任何一張圖——
兩個工作並行時會互相偷圖（那次 s 拿到了另一個工作的 Clarks 沙漠靴）。一次只跑一個。

## 雪靴單品圖還沒生成

`photos/items-gen/sh-sorel-caribou.jpg` 還沒有，同樣卡在上面那個配額。
待買清單裡 Sorel 那列目前沒有縮圖，其餘四件十二月單品（Batoner 針織外套、
Still By Hand 錐形褲、Baracuta G9、Clarks 沙漠靴）都已經有了。

## About Companions 法蘭絨單品圖是上色的不是生成的

`photos/items-gen/shirt-flannel-blue.jpg` 目前是拿 `shirt-white-ls.jpg` 重新上色做的，所以跟白襯衫是同一張畫。
同樣等配額回來後（2026-12-14 之後）重生一張真的。
正確規格：窄領（不是扣領）、直筒身、圓弧下襬、左胸一個無蓋貼袋、素面。

## 雪地日常：三套穿搭還沒進網站

2026-11-27 做了雪地日常（不是滑雪時）的從頭到腳規劃，購物清單已經進 `shopping.json`
的「滑雪・雪地日常」那格，但**三套實際搭配還沒建成 outfit**。

沒建的原因有兩個：①裝備還沒買，把沒買的東西加進 `items.json` 會讓衣櫃出現其實沒有的衣服
②插畫要等 agy 配額（跟上面那兩件一起做）。

等雪靴、底層衣、配件買齊之後要做的事：
1. `items.json` 新增：`sh-columbia-snow`（雪靴）、`base-merino-top`、`base-merino-bottom`、
   `cap-beanie`、`gaiter-neck`、`glove-wp`
2. `outfits.json` 的 `scenes` 加一個「雪地」，三套 outfit 的 `scenes` 都填它、`temp` 用現有的「冷」
   （不要新增 temp 值，`.tt i.{溫度}` 的 CSS 只寫了熱／涼／冷）
3. 三套內容（以下是 2026-11-27 定好的，直接照抄）：

- **雪地 1・移動日**：美麗諾長袖 ＋ knit-grey ＋ Mammut 硬殼／底層褲 ＋ p-grey 深灰彈性長褲／
  Darn Tough 中筒厚襪 ＋ Columbia BUGABOOT CANYON。重點是好穿脫，機場、新幹線、旅館一直在脫外套脫鞋。
- **雪地 2・村裡吃飯逛街**：美麗諾長袖 ＋ shirt-flannel-blue 法蘭絨敞開 ＋ Mammut／
  底層褲 ＋ p-black／雪靴。帽子脖圍手套全上。
- **雪地 3・溫泉街拍照**：美麗諾長袖 ＋ Batoner 針織（12 月買）＋ oqLiq 炭灰（版型比 Mammut 乾淨、
  沒有袖子 logo）／底層褲 ＋ p-black／雪靴。這套是拍照用的，oqLiq 帽子較小、雪大的話還是換 Mammut。
