# 待辦（不在購物清單裡的）

## 角色插畫 r、s 與雪靴單品圖：已排自動補圖，不用人管

**狀態**：2026-12-07 補完 n、o、p、q 四張。r（MA-1）、s（格紋法蘭絨）與
`photos/items-gen/sh-sorel-caribou.jpg` 卡在 agy 圖片生成配額
（HTTP 429 RESOURCE_EXHAUSTED，約 167 小時後重置 → **2026-12-14**）。
high／medium／low 三個模型層級共用同一個圖片生成後端配額，換層級沒用。

**已排程**：`tools/autogen.sh` 由 launchd `com.tunglinli.outfit-regen`
每天 11:13 跑一次，2026-12-14 之前直接 exit（不然每敲一次白燒約 20K 訂閱額度）。
配額一回來就補圖、接上 `shopping.json` 的雪靴縮圖、`data-v` 加一、commit、push，
並跳 macOS 通知。三張都生完會自己 `launchctl bootout` 並刪掉 plist。
完成紀錄放在 `tools/.generated/`（已 gitignore），日誌在 `~/Library/Logs/outfit-regen.log`。

想手動停掉：`launchctl bootout gui/$(id -u)/com.tunglinli.outfit-regen`

🔴 **不要同時跑兩個生圖工作**。2026-12-07 踩到：`gen_ref.sh` 找不到自己 conversation
資料夾裡的圖時，原本會退而抓 brain 底下任何一張比本輪新的圖，兩個工作並行就互相偷圖
（那次 s 拿到了另一個工作的 Clarks 沙漠靴）。那段退路已經移除，但一次仍只跑一個。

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
