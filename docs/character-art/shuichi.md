# 佐伯修一 · 账本旁的前任老板

**06 影院 · 待作者试玩**　沿用修一站姿与坐姿。暗场取 `read_left` 闭眼帧，[亮灯](../cinema/10-lit.png)换回坐着抬眼。按最小改动原则用独立贴字层接续[裤腿](../cinema/07-leg.png)、[许平手中](../cinema/12-hand.png)和[栏杆](../cinema/13-rail.png)，保留原服装与图集。请复看[暗场邻座](../cinema/09-hold.png)中父子间距。

[角色索引](README.md#人物索引) · [原尺寸](../shuichi/side-1.png) · [四倍站姿](../shuichi/side-4.png) · [透明全身四姿](../shuichi/side-transparent.png) · [表情试演](expressions.html#saeki) · [实机片段](../shuichi/scenes)

## 首次交钥匙

按作者反馈，进门先让陆闻站在门边。修一在台后[朝左招呼他](../luwen/scenes/opening-handover.png)，等他走近再聊明早开门的事。[「我来吃早饭。」](../luwen/scenes/opening-breakfast.png)是本次试写，留给玩家判断修一是惦记店还是单纯想吃饭。旧版朝右招呼会背对来人，现仅调整交接时的朝向，19:40 仍从原位开始。沿用原动作与表情资源，三条首夜路线已做动作回归，停顿和语气待作者试玩。

![佐伯修一站在柜台后、坐着翻账、叠布和走向门边的全身展示](../shuichi/side-lineup.png)

听到尽头那把椅子响，佐伯手里的布停了一下。等客人走了，他一手撑着吧台，先擦椅面，再转回台面，把布沿原来的折痕叠好。看[停手与放下](../shuichi/scenes/cloth.gif)和[擦椅与收布](../shuichi/scenes/wipe.gif)。

## 当前版本

| 项目 | 记录 |
|---|---|
| 依据 | 2026-12-21，V1，从 `81b667a` 开始。采用本次文字角色卡、[首夜人物](../CHARACTERS.md)和[现有剧本](../../assets/story/tuesday.json)。未另附佐伯立绘。像素密度对照店里已有的陆闻、林澄、江岚和陶叔 |
| 作者指定 | 约 68 岁的日本男性，在下层城区经营这间小餐馆多年。瘦，肩稍垂，脊背微弯。银灰短发往后梳，额头和眼角有细纹。沉稳、克制，有一点距离感。避免大笑、刻意悲伤、武士造型、和服、高帽和高级餐厅制服 |
| 本版选择 | 直襟靛蓝工作外套，露出一条米白衬衫前襟。浅灰腰围裙和袖口只在边缘磨浅几格。宽裤、低口旧工作鞋。白布平时叠在腰边，取出后留在手里或账本前。下巴指门时只抬一点，闭口后眼睛仍能看清 |
| 实际身份 | [主线](../../counter/house.gd)的 `profile.id` 为 `saeki`，演员键 `owner`。沿用原文中的“老板”称呼。临时交接、首夜、日常营业、回看及[终端](../../home/device.gd)使用同一形象。老原型 `npc_owner` 仍用原绘制 |
| 出场边界 | 餐馆横向全身，包含面向柜子的背影。游戏里柜台遮住工作人员的腿，展示图把全身画全。终端复用侧身裁切。没有另加街区、住所行走或顾客用餐动作，没有新对白、出场或剧情解释 |
| 待作者体验 | 重点看[两句简短回应](../shuichi/scenes/reactions.gif)、[听见椅响时的目光](../shuichi/scenes/still.png)和[慢慢擦椅的力度](../shuichi/scenes/wipe.png)。以下为制作与技术复查记录，人物气质和演出节奏留给作者评价 |

## 动作接入与画面证据

数字是当前剧本 `n`，便于定位画面。播放依靠 `act`、`gestures`、`expressions`、身份和现场状态。标签后的数字为帧数。原速 GIF 由 30 Hz 游戏连拍裁取，相关段落按顺序拼接，擦椅片段去掉测试特意插入的 6 帧暂停。全身动作 GIF 从源稿导出。

| 场景 | 实际触发点 | 标签与帧数 | 退出与恢复 | 证据 |
|---|---|---|---|---|
| 交接、柜台营业 | 默认站定、说话、终端头像 | `idle_left` 3、`idle_right` 3、`speak_left` 4、`speak_right` 4 | 循环，交接按首句、交代和收尾选口气。日常交谈结束回到待机 | [交接](../shuichi/scenes/handover.png) · [日常](../shuichi/scenes/daily-2.png) · [终端](../shuichi/scenes/saeki-device.png) |
| 吧台往返 | 工作位移动、推水后走回、收店及日常巡看 | `walk_left` 16、`walk_right` 16 | 按位移循环，到站转入现场动作。日常由原逻辑调度 | [左行](../shuichi/side-walk_left.gif) · [右行](../shuichi/side-walk_right.gif) · [往返](../shuichi/scenes/water.gif) |
| 账本前落座 | 26 门边小凳，95 推水后回位 | `settle_right` 12 | 单次，坐稳转看账。快翻页保留坐姿 | [全身](../shuichi/side-settle_right.gif) · [现场](../shuichi/scenes/settle.png) |
| 看账、说话 | 已坐下，随方向和发言状态切换 | `read_left` 3、`read_right` 3、`book_speak_left` 4、`book_speak_right` 4 | 循环，表情提示优先。起身后改站姿，账本留在原处 | [账本前的动作](../shuichi/scenes/ledger.gif) |
| 翻页、指门、抬眼 | 34 翻空白页，51 用下巴指门后，121 缓存 A 看陆闻 | `page_right` 11、`chin_left` 8、`glance_right` 8 | 各演一次，回到看账或下一句。翻页时独立账本让位给手中书页 | [空白页](../shuichi/scenes/page.png) · [下巴](../shuichi/scenes/chin.png) · [抬眼](../shuichi/scenes/glance.png) |
| 起身、推水 | 85、88、91 按选中盐量起身，92 `water`，152 再起身 | `rise_right` 12、`serve_right` 16 | 起身单次，推水只在经过杯子时按步幅播放。杯子仍按原时限到达 | [起身](../shuichi/side-rise_right.gif) · [水杯](../shuichi/scenes/water.png) |
| 提桶 | 153 `bucket`，移动到门边 | `pail_left` 23 | 单次，桶随握点升降，落地后留在接伞位置 | [实录](../shuichi/scenes/pail.gif) · [落桶](../shuichi/scenes/pail.png) |
| 椅响 | 159 江岚落座，162 `pause`，163 `fold` | `open_right` 10、`still_right` 3、`place_right` 13 | 各一次，叠布和停顿保留尾帧。放下时从手中交给台面 | [落布](../shuichi/scenes/place.png) · [汤面上桌后](../shuichi/scenes/n222.png) |
| 擦椅面与台面 | 323 `wipe` 走到尽头，330 `fold` 返回 | `bring_right` 16、`wipe_right` 39、`return_left` 16、`tuck_right` 15 | 去回程随步幅，擦一遍后持布停住，回位折好塞回腰间 | [实录](../shuichi/scenes/wipe.gif) · [英语窗口](../shuichi/scenes/wipe-en.png) · [折回](../shuichi/scenes/tuck.png) |
| 收拾 | 410 林澄离开，433 `dim` 后合账 | `dishes_right` 14、`close_right` 17 | 各一次，碗碟落下，合拢的账本收到柜台下 | [碗碟](../shuichi/scenes/dishes.png) · [合书](../shuichi/scenes/close.png) · [连拍](../shuichi/scenes/closing.gif) |
| 转身 | 438 收店到 x=75，日常走到 x=79 触发 `TURN_AWAY` | `away_left` 3 | 面对柜子、背对镜头循环待机。说话、转头或再次移动即切走 | [背影](../shuichi/side-away_left.gif) · [收店](../shuichi/scenes/closing.png) |
| 对白和旁白 | 30 纠正，43 淡答，348 点头，428 芯片 C 叮嘱等 | `book_correct_right`、`book_laconic_left`、`nod_right`、`warn_right` 等 144 组，每组 6 帧 | 每条从头演一次，停在睁眼帧。缺提示用现场普通动作，工作和持物优先 | [纠正](../shuichi/scenes/correct.png) · [点头](../shuichi/scenes/nod.png) · [叮嘱](../shuichi/scenes/warn.png) |

## 表情和视线

![实机上排为纠正、淡答、指门。下排为抬眼、宽慰、点头](../shuichi/scenes/acting.png)

[六段并排试演](../shuichi/scenes/acting.gif) · [全部 36 种](../shuichi/side-expressions.png) · [写稿用词和示例](expressions.md#佐伯修一的站姿与坐姿)

18 种发言和 18 种无声反应各有站坐两姿、左右两向。画眉眼时用眼神落点、眉尾和嘴角区分“纠正”“回绝”“宽慰”。推水、叠布、擦椅时先完成手上的事。抬眼和停手用人物本身的反应表达，省去这两处独立的感叹号，仍保留对话标记和选中提示。

[周二](../../assets/story/tuesday.json)共 353 条事件，本次只给其中 65 条加了佐伯的演出字段。48 处表情和 29 处手势有 12 处重叠，用 `door` 或 `bar` 指定视线。正文、中英译文、顺序、条件和交易保持不变。后续写作按 `saeki` 选表情，姿势和方向由现场决定。

## 像素、支点与遮挡

- 每格 80×92。原点 `(40,4)`，站姿发顶约 y=5、鞋底 y=87，可见高度 83 格。腰背略弯，全身约 3.8 头身。低凳支点 `(40,58)`。游戏沿用原工作人员位置 `(94,58)` 和舞台 3 倍显示。联系人在 52×52 框内放大 2 倍，头向前倾，中心向右修正 9 像素。
- 工作人员速度 113 格/秒。完整双步 48 格，16 帧，起步索引 4。手随对侧腿摆，推杯和拿布时维持握点。落座远脚先动，近脚再跟。低凳两脚仍踩地，另核对[起身](../shuichi/side-rise_right.gif)。坐下和起身分别设时长。
- 人物身体在柜台后画到舞台 y=109 之前。只有工作手臂、手指、布、账本和碗碟等前景层可以跨过台沿。杯子从 x=143 滑到 213，先等手掌靠近 0.24 秒，正常与偏咸分支仍分别在 0.91 和 0.42 秒到达。提桶沿握点下移，桶沿落在 `(77,153)`。继续使用江岚放伞的旧桶。
- 摊开的账本左上角 `(90,106)`。`Book` 层取合书第 1 帧作台面图，合到第 12 帧后由 `Stored` 层收进柜台。叠好的抹布从放布第 10 帧取样，落在 `(93,112)`。擦椅时布的下沿到 y=139，转回台面到 y=112。江岚走向门口取伞时，陆闻从上菜位退到中间 x=192，避开佐伯在 x=134 俯身的范围。详见[三处遮挡对照](../shuichi/scenes/compare.png)和[案例 15](cases.md)。
- 续玩读取原有事件游标和已选分支，按顺序重建坐姿、账本和擦布状态。当前工作动作已发生时，直接显示结果。没有新增存档字段。看[放布后](../shuichi/scenes/continue-163.png)、[手中有布](../shuichi/scenes/continue-327.png)及[收好账本后](../shuichi/scenes/continue-433.png)。

## 源稿与重导

`saeki` 是剧情 ID。[同名文件](../../assets/story/saeki.json)存放故事和联系人，故美术使用 `shuichi`。在主工程根目录运行下列命令，保留 Aseprite 手修。修改图集后第二条命令同步试演页。`-RebuildSource` 会用 Lua 覆盖同名源稿，仅在备份并确认要重建时使用。

```powershell
powershell.exe -NoProfile -ExecutionPolicy Bypass -File .\assets\aseprite\export.ps1 -Character shuichi
python tools/check_expressions.py --refresh
```

| 用途 | 文件 |
|---|---|
| Aseprite 编辑与数据 | [18 层源稿](../../assets/aseprite/shuichi/side.aseprite) · [帧表](../../assets/aseprite/shuichi/side.json) · [人物配置](../../assets/aseprite/shuichi/config.json) · [色板](../../assets/aseprite/shuichi/palette.lua) |
| 重建与复查 | [身体和动作](../../assets/aseprite/shuichi/side.lua) · [五官](../../assets/aseprite/shuichi/face.lua) · [六帧表演](../../assets/aseprite/shuichi/acting.lua) · [时长](../../assets/aseprite/shuichi/acting.json) · [导出与预览](../../assets/aseprite/README.md#佐伯的低凳和台面道具) |
| 运行时 | [整图](../../assets/characters/shuichi/side.png) · [柜台后](../../assets/characters/shuichi/side-back.png) · [柜台前](../../assets/characters/shuichi/side-front.png) · [账本](../../assets/characters/shuichi/ledger.png) · [抹布](../../assets/characters/shuichi/cloth.png) · [动作映射](../../assets/characters/shuichi/atlas.json) |
| 场景 | [角色选择](../../counter/person.gd) · [姿态与物件恢复](../../counter/shuichi.gd) · [首夜动作](../../counter/saeki.gd) · [桌面](../../assets/maps/diner/props.gd) · [营业恢复](../../counter/house.gd) · [联系人头像](../../home/device.gd) |
| 写稿和验收 | [词表](../../assets/characters/expressions.json) · [检查脚本](../../tools/check_expressions.py) · [试演](expressions.html#saeki) · [首夜路线](../../tests/saeki.gd) · [佐伯专项](../../tests/shuichi.gd) |

## 复现与验收

沿用[隔离测试](../TESTING.md)。先准备含上述文件的工程副本和专用用户目录，确认导入成功。下面的 `$g`、`$qa` 沿用该文档，单次连拍使用空文件夹。完整路线同时验证首夜、次日与[周五](../shuichi/scenes/friday.png)。

```powershell
New-Item -ItemType Directory -Path "$qa\shots-A","$qa\steps-A"
& $g --path "$qa\project" --resolution 1152x648 --disable-vsync --fixed-fps 30 --quit-after 30000 res://tests/shuichi.tscn -- --route=A "--capture=$qa\shots-A" "--steps=$qa\steps-A" 2>&1 | Tee-Object "$qa\shuichi-A.log"
```

| 项目 | 本轮结果 |
|---|---|
| Aseprite 1.3.18.7 x64 | 源稿重开，1,160 帧、171 标签、12,877 个有图像的 cel。27 个动作标签和 144 组表情。整图和前后层均为 2560×3404，32 列、37 行，末行留空 24 格。检查透明硬边、越界、时长、标签内部重复帧、眼白、步态和图层合成。21 段源稿 GIF 逐帧有变化，8 段实机 GIF 均有变化 |
| 复导与反测 | 普通重导前后核对 35 个文件的 SHA-256，全部相同。隔离副本里用同名剧情文件、缩窄抹布裁框和提前一帧松手分别反测，均被拦截 |
| Godot 4.8 | 只用隔离工程与独立用户目录。专项逐一播放 144 组并检查重启、慢读、缺省与错误标记，在 30、60、120 Hz 检查左右往返。实机 A 中文 1152×648、B 英文 1280×720、C 中文全屏 1920×1080，命中本分支佐伯提示 57、54、60 处，`SAEKI_PASS` 分别 852、843、859 项 |
| 中断和续玩 | 擦椅时暂停 6 帧，动作冻结。三线各在 34、153、159、162、163、323、327、330、433 保存并由标题继续。核对状态、钱、库存、账目与分支，还检查了 222 的原有续玩。退回标题再回看，没有改写周五进度 |
| 写稿和回归 | 五人共 233 条表情提示通过检查。工程内和离线单文件各验证 550 种有提示的搭配与 16 种普通搭配，含逐帧、复制、粘贴和六档屏宽。常规首夜、其他四人、旧章五线、旧吧台、跨进程续玩、三日营业、鼠标与键盘回归通过。独立昼夜测试只验证启动。本次未制作发行包 |

下次若改椅面高度或工作站位，连看取伞、擦椅、折布和下一位客人到店。若新增故事地点，先实测镜头和道具位置，再决定沿用哪些姿势。
