# 陆闻 V3 · 动作与场景

[角色制作档案](character-art/README.md) · [初版与修订版对照](character-art/cases.md) · [首夜人物](CHARACTERS.md)

## 首次进门

作者要求给接店铺垫，陆闻进门时要留在门口。现版先读[黑屏独白](luwen/scenes/opening-prologue-3.png)，[门口应声](luwen/scenes/opening-handover.png)后，等修一说钥匙放在哪儿才[绕进吧台](luwen/scenes/opening-approach.png)，走到钥匙前再接话。沿用工作装和现有步态。周二 19:40 恢复首夜站位。

试写把帮忙的时间暂定为三个礼拜。送豆腐的人头一回直接问陆闻要几板，呼应他在店里被自然需要的愿望。具体时长、独白和步行节奏待作者试玩。隔离工程已检查进门站位、途中连续输入及到位后恢复对话。

## 动作版本

**当前版本沿用 V3 步态与 36 组表情，微调脸型和眼神。** 作者已同意沿用 `b9449c5` 的动作方案。初版按《层间食堂》角色卡与美术规范的文字设定制作，未取得细节图和简化图。新版眼神和表演节奏待作者看过游戏后确认。

## 2026-12-21　脸颊、下颌与眼白

![上排为修订前，下排为本轮相同朝向和帧位](luwen/scenes/face-v3.png)

作者觉得陆闻偏瘦、眼睛显突，希望保留辨识度。这里依次看待机、关心、提问、沉思、回避和疲倦。下排放宽脸颊与下颌，压低眼白明度，收住常用表情的上眼缘。眼睛仍保留两行瞳孔，眉眼间留亮肤色。工作装和居家服共用同一套 `head` 和 `acting.face`。[本版 36 组表情](luwen/scenes/faces-current.png) · [工作中](luwen/scenes/chop.png) · [住所](luwen/scenes/pc.png)

用 `4748e36` 备份比对工作装 660 帧与居家服 601 帧，变化只在 `Face` 和 `Expression`。保留头发、义体、动作帧序、时长、事件和街区小人。游戏实录与下方六段对白已更新。街区、取送、错误交付、持盘续玩、暂停、住所交互及对白 A/B/C 已回归。旧眼神对照保留上一轮排查记录，主观效果待作者体验。

## 眼神与对白表演

[打开表情试演](character-art/expressions.html) · [36 种表情与用法](character-art/expressions.md) · [独立表情层源稿](../assets/aseprite/luwen/side.aseprite)

![同一姿势上排为表情初稿，下排为眼神修订](luwen/scenes/eyes.png)

从左到右为待机、关心、疑问、沉思、回避、疲倦。上排为上一轮表情初稿，下排为解决频繁眯眼后的同一动作与帧位。作者反馈陆闻常像眯着眼。原因是眉、刘海与眼线挤在一起，低头时瞳孔只剩细线。现在给眉眼间让出亮肤色，补出深色瞳孔和暖白眼白。待机每 2.97 秒眨一次眼，闭眼 90 毫秒。保留笑、咳嗽、叹气时的短暂闭眼。表情收尾都能看到眼睛。

![每秒三十帧采集的首夜表演，按原速并排回放](luwen/scenes/reactions.gif)

上排依次为[关心陶叔](luwen/scenes/55-care.png)、[想起煮蛋](luwen/scenes/216-ponder.png)、[咳嗽掩笑](luwen/scenes/cover.png)。下排为[想道歉](luwen/scenes/362-unsaid.png)、[听到林澄的试探](luwen/scenes/381-alert.png)、[避开视线](luwen/scenes/382-avert.png)。图形版 A 线截取六段连续画面，各自从字幕出现附近开始，短片段在末帧等待，合图末尾多停约 0.7 秒。画面中“小原”是专项测试输入的玩家名。

| 触发与结束 | 表演和证据 |
|---|---|
| 说话 18 种，听者或旁白 18 种 | 首夜 353 条事件的中英文与顺序保留。选 24 种放在 49 处，其中本人台词 27 处、无声反应 22 处。另 12 种留给后续剧本 |
| 第一位客人入座后停刀 | 在 42 仍切葱，52 入座后专心接单。55、61 面向右边的陶叔，64 转回老板。见[向右关心](luwen/side-care_right.gif) |
| 空手站定、字幕有提示 | [掩笑](luwen/side-cough_left.gif)先提肩再抬手，[欲言又止](luwen/side-unsaid_left.gif)只短暂张口。倾听、观察、端详循环，其余播一次收住。翻页重新判断，停顿和姿势不写入存档 |
| 两人同场 | 363、365、381、385、392 同一句分别标两人的反应。382 [回避](luwen/side-avert_left.gif)时[保存再继续](luwen/scenes/continue-avert.png)，保留芯片。383 敲台优先，385 收手后[愣住](luwen/scenes/385-freeze.png)，410 看着[留下的芯片](luwen/scenes/410-ponder.png) |
| 两套衣服，左右各画 | 工作装随首夜实装。居家服已验证相同词表和普通说听，未新增住宅剧情。试演可看[托腮](luwen/home-ponder_left.gif)和[揉太阳穴](luwen/home-weary_right.gif)。操作物件、行走、服务与持盘时仍做原来的动作 |

### 动作标签与首夜触发点

两套衣服均有以下表演。标签末尾加 `_left` 或 `_right`，数字为每个方向的帧数。“首夜”列按[当前事件](../assets/story/tuesday.json)的 `n` 列出位置，部分只在特定选项触发。实际按表情字段选动作。没有分配给台词的动作可在[试演页](character-art/expressions.html)查看。游戏测试逐一播放了所有组合。

| 本人说话 · 标签与帧数 | 首夜 | 无声反应 · 标签与帧数 | 首夜 |
|---|---|---|---|
| 招呼 `greet` 6 | 备用 | 倾听 `heed` 5 循环 | 392 |
| 微笑 `smile` 6 | 212、298、310 | 点头 `nod` 5 | 428 |
| 打趣 `tease` 7 | 187、226 | 观察 `notice` 6 循环 | 134、163、247、323 |
| 关心 `care` 7 | 55 | 端详 `examine` 7 循环 | 110、225、377 |
| 安慰 `comfort` 8 | 291 | 沉思 `ponder` 15 | 113、216、410 |
| 道歉 `sorry` 7 | 备用 | 欲言又止 `unsaid` 7 | 273、362、408 |
| 疑问 `ask` 6 | 61、101、252、395、404 | 忍笑 `amused` 7 | 备用 |
| 反问 `retort` 6 | 64、254、285 | 掩笑 `cough` 18 | 256 |
| 追问 `press` 7 | 378 | 释然 `relief` 7 | 363 |
| 解释 `explain` 9 | 148、205 | 惊讶 `surprise` 6 | 备用 |
| 迟疑 `hesitate` 8 | 364、424 | 愣住 `freeze` 6 | 369、385 |
| 遮掩 `deflect` 7 | 118、258 | 尴尬 `awkward` 7 | 365 |
| 无奈 `resigned` 7 | 172、260 | 警觉 `alert` 5 | 381 |
| 认真 `serious` 7 | 125、372、389 | 回避 `avert` 6 | 382 |
| 坚定 `resolve` 6 | 备用 | 担忧 `worry` 6 | 备用 |
| 警告 `warn` 8 | 备用 | 忍怒 `simmer` 9 | 备用 |
| 生气 `angry` 9 | 备用 | 难过 `grief` 7 | 备用 |
| 低落 `sad` 8 | 备用 | 疲倦 `weary` 14 | 备用 |

## 角色识别与反馈

| 项目 | 当前做法 |
|---|---|
| 身份 | 主线 ID `player`，场景角色 `cook`，美术目录 `luwen`。显示名可由玩家修改 |
| 第一眼 | 设定约 30 岁，偏瘦，黑色短碎发，眼神略倦，肩膀放松。先看出他刚接手餐馆 |
| 近看 | 保留自然耳廓。候选稿将细接缝、两枚触点、颈侧嵌入接口和黑屏腕机放在人物自身左侧。用来提示过往经历，具体履历待作者核定 |
| 缩小取舍 | 保留黑发、蓝肩和棕围裙。背面画系带，可见侧留一点青色。避开旧头带、耳机、发光袖标与整条机械臂 |
| 取色示例 | [本角色色板](../assets/aseprite/luwen/palette.lua)中的轮廓 `#141421`、衬衫 `#243D5C`、围裙 `#764133`、便装 `#689291` 和接口 `#62DED6`。其他人物另定配色 |

| 版本 | 反馈与决定 | 可核对的结果 |
|---|---|---|
| `72667bb` 初版 | 作者建议在家脱下工作服。保留可识别的脸、发型与腕机 | [营业](luwen/scenes/door.png)和[居家](luwen/scenes/home.png)采用不同服装 |
| `b9449c5` 修订 | 作者指出走路不协调。重画步态、摆臂和躯干朝向，保留其他动作。作者同意后续沿用该方案 | [原速往返](luwen/scenes/home-walk.gif)和[错误案例](character-art/cases.md)。本页的往返动画已用新版眼神重录 |
| 2026-12-20 表情修订 | 作者希望留出后续剧情用的表情，并指出眼睛经常看不见 | [代表帧](luwen/scenes/expressions.png)与[六组前后对照](luwen/scenes/eyes.png)。保留原有步态和左右特征 |

陆闻回到住所会换上灰青色圆领长袖、深色长裤与布拖鞋，收起围裙、木勺和布巾。保留原有发型、左脸两枚触点、颈侧接口和左腕旧终端。查看墙上合影时抬眼托腮，调收音机时低头伸手。聊天记录中保留工作装头像。

| 街区 | 首夜 | 居家 |
|---|---|---|
| ![街区行走](luwen/street-walk_down.gif) | ![切葱](luwen/side-chop_left.gif) | ![看照片](luwen/home-inspect_photo_left.gif) |

## 步态修订

![Godot 住所往返实机录制](luwen/scenes/home-walk.gif)

上图来自隔离工程的 113 张连续画面，按每秒 30 帧采集，截取了房间内的行走区域。用键盘模拟输入向左走、停下、向右折返，再向左停步。下表为独立动作预览，角色原地循环便于观察摆臂和支撑脚。

| 工作装 | 便装 | 持盘 |
|---|---|---|
| ![向左走](luwen/side-walk_left.gif) | ![向右走](luwen/home-walk_right.gif) | ![托盘保持水平](luwen/side-carry_walk_left.gif) |

- 横向每个方向从 6 帧改为 16 帧，左右脚相隔 8 帧。脚跟先落，重心移过支撑脚后脚尖离地。肩膀随步伐轻转，远臂置于身体后方，手腕摆幅收小。工作装、居家服与持盘动作共用[步法](../assets/aseprite/luwen/gait.lua)。另有[工作装右行](luwen/side-walk_right.gif)和[便装左行](luwen/home-walk_left.gif)。
- 角色移动 64 个场景像素走完一周期，每移动 4 像素换一帧。游戏按真实位移播放，在每秒 113 像素时约 0.57 秒一个周期。源稿和原地 GIF 每帧 40 毫秒，便于看清姿势。街区四向小人仍用每方向 4 帧，按场景速度 200 和周期距离 80 播放，头发与脸同起同落。
- 步态修订时把旧提交 `72667bb` 的源稿交给新检查，复现了近侧手腕突跳、持盘头部跳动和街区五官错位。10 个行走片段通过校验。当时其余 71 帧的像素和时长与初版逐帧一致。本轮另改了横向眉眼与待机时长。详见[后续角色检查方法](../assets/aseprite/README.md#行走动作的制作与检查)。

## 现有出场与遮挡

| 实例与身份 | 绘制与原点 | 动作来源与退出 |
|---|---|---|
| `counter/block → street → daytime` 及旧 `nighttime` 的 Player | `restaurant/shared/player.tscn` 的 Sprite2D，16×20 居中，2 倍，脚底在中心下 18 像素，提示在上层 | 键盘与寻路共用实际位移。到达、禁用、阻挡时停步 |
| `room → chapter_room → house → saeki / daily`，Staff 中的 cook，档案 player | `person.gd` 节点 (217,56) 起，Stage 3 倍。头顶附近为原点，鞋底 y=79，台面局部 y=53。身体在 Counter 后，前手与托盘在台面上、Diners 后 | 对话随字幕，移动沿用 move_to 与 reached。经营动作读取成功事件和托盘。首夜读取舞台提示与实际位置 |
| `appointment` 的 Cook，`door` 的 cook | 赴约 3 倍，仍在台后。门外 (405,368)，2.7 倍全身 | 迎接走到 200 后转听回忆。门外看右侧 |
| `home → apartment` 的 Cook | Room 3 倍，头顶 y=90，落脚 y=169 | A/D 或目标移动，抵达后随照片、收音机和电脑面板进入与退出交互 |
| [08 主线住所](residence/README.md) 的 Resident | 终端 (215,90)，梦里床头 (116,79)，近远掌根 (94,107) | 复用居家服、电脑操作及向左查看的接触帧。玻璃淡去时保留抵墙姿势，下次回到终端恢复原动作。掌印明暗待作者确认。 |
| `home/device.gd` 对话记录中发言人 cook | 52×52 裁切，复用同一人物头肩，不影响其他联系人 | 随记录创建、关闭 |

## 源稿与导出

三个视角共 **1,281 帧、185 个标签**。每个源稿都保留图层、帧标签与毫秒时长。横向的工作装与居家服共用[逐帧表演](../assets/aseprite/luwen/acting.lua)和[时长与代表帧](../assets/aseprite/luwen/acting.json)，各有独立的 `Expression` 层。左右方向分别绘制头发与义体细节。坐姿和进食继续由顾客负责。

| 可编辑源稿 | 格子与原点 | 图集与帧表 | 预览 |
|---|---|---|---|
| [street](../assets/aseprite/luwen/street.aseprite) · 7 层 20 帧 8 标签 | 16×20，(8,10)，脚底 (8,18) | [64×100](../assets/characters/luwen/street.png) 四列下、上、左、右，首行待机、下四行行走。[JSON](../assets/aseprite/luwen/street.json) | [原尺寸](luwen/street-1.png) · [4 倍](luwen/street-4.png) · [右行](luwen/street-walk_right.gif) |
| [side](../assets/aseprite/luwen/side.aseprite) · 14 层 660 帧 94 标签 | 64×88，(32,4)，脚底 (32,83) | [1024×3696](../assets/characters/luwen/side.png) 每行 16 格，末尾 12 个透明格不索引。[背层](../assets/characters/luwen/side-back.png) · [前层](../assets/characters/luwen/side-front.png) · [JSON](../assets/aseprite/luwen/side.json) | [原尺寸](luwen/side-1.png) · [4 倍](luwen/side-4.png) · [行走](luwen/side-walk_left.gif) |
| [home](../assets/aseprite/luwen/home.aseprite) · 11 层 601 帧 83 标签 | 64×88，(32,4)，脚底 (32,83) | [1024×3344](../assets/characters/luwen/home.png) 每行 16 格，末尾 7 个透明格不索引。[JSON](../assets/aseprite/luwen/home.json) | [原尺寸](luwen/home-1.png) · [4 倍](luwen/home-4.png) · [行走](luwen/home-walk_right.gif) |

横向站姿高约 80 像素、头高 19 像素，约 4.21 头身。采用 64 像素格宽给递盘和键盘伸手留边。切葱接触点在舞台 (204,107)，敲台在 (218,109)。持盘相对原点为 (±14,34)，递盘前三帧依次为 (−14,34)、(−18,30)、(−22,33)，第四帧松手。面向与步幅均在[运行时映射](../assets/characters/luwen/atlas.json)中。手臂和托盘在需要时分层，菜品、对话气泡、高亮和蒸汽仍由场景绘制。

## 已接入动作及实机证据

表中方向共用的帧数按每个方向计算。除注明单次外均循环或保持。动作切换只更新显示，暂停时冻结。移动打断单次动作时按当前位移与托盘回到相应步态。读档从现有位置、舞台状态和托盘恢复，动画不写入存档、不再次执行交易。

| 场景 | 实际触发点 | 标签与帧数 | 退出条件 | 证据 |
|---|---|---|---|---|
| 街区和旧顶视 | 键盘或点击后的实际位移 | 四向 `idle` 1、`walk` 4 | 停步、禁用或受阻保留方向。右向帧号模 4 为 3 | [街区](luwen/scenes/street.png) · 专项方向与提示检查 |
| 门外、吧台、赴约、追到门口与折返 | `move_to`、实际横向位移 | 左右 `walk` 16、`idle` 3 | 到达沿用原信号。相同方向连续下达移动不重启 | [门外](luwen/scenes/door.png) · [赴约](luwen/scenes/lin-memory.png) · 主线 B 追出 |
| 对话 | `speaking`，或有字幕且朝向对方 | 左右 `talk` 3、`listen` 2 | 字幕消失、行走或场景动作接管 | [对话](luwen/scenes/talk.png) |
| 首夜切葱 | `chop` 有效、无 `box`、尚未接单且站在 217 | `chop_left` 4 | 客人入座接单、离开位置或收起案板时停止，原道具层只留葱 | [切葱](luwen/scenes/chop.png) · 节点 42 |
| 首夜敲台 | `tap` 生效并抵达 210 | `tap_right` 4 | `stop` 或离开即停 | [敲台](luwen/scenes/tap.png) · [GIF](luwen/side-tap_right.gif) · 节点 383、385 |
| 灶台 | `shift.start` 成功、`try_heat_timing` 成功 | `cook_start_right` 4、`heat_right` 3，单次 | 结束或移动。开面板、无效菜谱均不启动 | [开工](luwen/scenes/start.png) · [火候](luwen/scenes/heat-action.png) |
| 取餐 | `shift.collect` 成功 | `pickup_left` 3，单次 | 完成后持盘，移动可提前切换。出锅本身不取餐 | [取餐](luwen/scenes/pickup.png) |
| 持盘和对话 | `shift.tray` 非空，叠加移动和对话 | 左右 `carry_idle` 2、`carry_walk` 16、`carry_talk` 3、`carry_listen` 2 | 交付成功后退出。误送、对话、暂停与续玩保留 | [行走](luwen/scenes/carry.png) · [续玩](luwen/scenes/resumed.png) · [发言](luwen/scenes/tray-talk.png) · [误送](luwen/scenes/wrong.png) |
| 上菜 | `_arrived` 内 `shift.serve` 成功 | `serve_left` 4，单次 | 顾客立即进入 EAT，餐品显示等手松开后交接。移动中断则立即移交 | [递盘](luwen/scenes/serve.png) · [交接后](luwen/scenes/served.png) · [空盘动作](luwen/side-serve_left.gif) |
| 住所 | 新旧住所创建便装形象，A/D 或点击移动 | 左右 `idle` 3、`walk` 16 | 停步保持朝向，床保留原交互 | [居家](luwen/scenes/home.png) · 连续移动检查 |
| 住所物件 | 抵达照片、收音机或电脑后打开相应面板 | `inspect_photo_left`、`inspect_left`、`use_pc_right` 各 3 | 面板关闭恢复待机 | [照片](luwen/scenes/photo.png) · [收音机](luwen/scenes/radio.png) · [旧版电脑](luwen/scenes/pc.png) · [打字](luwen/home-use_pc_right.gif) |
| 主线终端 | 打开电脑，创建 `cook` 的聊天头像 | 场景打字 3，头像复用工作装待机 3 | 关闭后停止打字 | [终端与头像](luwen/scenes/device.png) · 主线面板遮住场景人物，另有动作进入和退出断言 |

## 复现与验收

在项目根目录运行以下命令即可从已保存的源稿重导。绘制代码重建会覆盖同名源稿，操作前请阅读[工具说明](../assets/aseprite/README.md)。

```powershell
.\assets\aseprite\export.ps1 -Character luwen
python tools/check_expressions.py
```

- [导出脚本](../assets/aseprite/export.ps1) 调用 Aseprite 1.3.18.7 官方 CLI 和 Lua。独立重新打开三份源稿，核对图集、前后层合成、透明边缘、空帧、同标签重复帧、方向、时长、锚点和落脚线。普通重导后对照陆闻 38 份、林澄 16 份源稿、配置、帧数据、图集和预览，文件一致。旧表情初稿在待机第一帧触发了新加的眼睛可见性检查。
- 与 `3bd1276` 的 183 帧按标签、帧位和前后层对照。街区画面与时长一致。横向变化局限于头部区域，除待机外原动作时长一致。另比对本轮眼神修订前后的全部 1,281 帧。两次对照中的像素变化都位于格内 x=22～42、y=10～21，按零起算。
- Godot 4.8 在隔离工程和独立用户目录中重新导入。按 [TESTING](TESTING.md) 运行图形版表情 A 线、陆闻和林澄专项，抽查 [1152×648 实录](luwen/scenes)。另测英文 B、中文 C。模拟输入覆盖取餐、错误与正确交付、持盘存读、暂停恢复和重复下达移动。
- 试演页工程版与离线单文件版在 Chrome 中运行。检查 144 组陆闻表演和 10 种林澄表演、两种放大比例、暂停和逐帧、保留草稿、复制与粘贴，另查宽度 320～1440 的六档布局。
- 结果来自自动化与实机截图抽查。没有进行全程人工游玩、音频测量或发行包构建。

| 测试 | 通过结果 |
|---|---|
| `luwen` | 图形及无界面各 73 项，`LUWEN_PASS` |
| `luwen_expressions` | 两套衣服、两个方向共 144 组。A、B 英文、C 各触发 43、43、45 处，最终 `SAEKI_PASS` 分别为 855、852、857。各路线共享部分事件 |
| `saeki` 及 `lin` | 常规 A 155、B 英文 153、C 154。林澄专项 `EXPRESSIONS_PASS` 26、`LIN_PASS` 32、`SAEKI_PASS` 279 |
| `chapter` | accept 64、refuse 61、decline 62、later 63、defer 71。跨进程保存 43、恢复 22 |
| `counter_story` | 62，另跑存档 62、跨进程恢复 15 |
| `restaurant_smoke`、`pointer_shift`、`first_shift` | 142、81、普通与慢节奏均有通过标记 |
| `daytime_test`、`nighttime_test` | 各启动 240 帧，只有入口检查，无断言 |

按 [TESTING](TESTING.md) 配置隔离副本、导入并定义 `Invoke-BarStoryTest` 后，可额外执行下列专项测试。图形版 `--steps` 会在另建的空目录里逐帧保存选定的对白片段，省略它仍可用 `--capture` 保存重点截图。

```powershell
Invoke-BarStoryTest luwen luwen
Invoke-BarStoryTest LuLibrary luwen_expressions @('--expressions-only')
New-Item -ItemType Directory -Path "$qa\reactions","$qa\steps" -Force | Out-Null
& $g --path "$qa\project" --resolution 1152x648 --audio-driver Dummy --disable-vsync --fixed-fps 30 --quit-after 30000 res://tests/luwen_expressions.tscn -- --route=A "--capture=$qa\reactions" "--steps=$qa\steps" 2>&1 | Tee-Object "$qa\gui-reactions.log"
New-Item -ItemType Directory -Path "$qa\shots-luwen" -Force | Out-Null
& $g --path "$qa\project" --resolution 1152x648 --audio-driver Dummy --disable-vsync --fixed-fps 30 --quit-after 30000 res://tests/luwen.tscn -- "--capture=$qa\shots-luwen" "--walk-capture=$qa\shots-luwen" 2>&1 | Tee-Object "$qa\gui-luwen.log"
```

`--walk-capture` 指向一个已存在的独立文件夹，产生 `step-000.png` 起的逐帧截图。不需要每帧截图时可以省略该参数。专项测试还以每秒 30、60、120 帧的时间步长模拟六个横向行走片段，核对停止推进、完整步态和过循环点时的帧序号。

## 接入文件

- 街区使用 [restaurant/shared/player.tscn](../restaurant/shared/player.tscn)、[restaurant/shared/player.gd](../restaurant/shared/player.gd)。通用帧序列和时间计算在 [restaurant/pixel_track.gd](../restaurant/pixel_track.gd)。
- 横向角色在 [person.gd](../counter/person.gd) 选择身份，[luwen.gd](../counter/luwen.gd) 处理动作，[room.gd](../counter/room.gd) 对接经营和绘制层。[saeki.gd](../counter/saeki.gd)、[props.gd](../assets/maps/diner/props.gd)、[appointment.gd](../counter/appointment.gd) 传递剧情状态并移除重复刀具和手指。
- 住所使用 [home.gd](../home/home.gd)、[apartment.gd](../home/apartment.gd) 和 [device.gd](../home/device.gd)。[luwen.tscn](../tests/luwen.tscn) 与 [saeki.gd 测试](../tests/saeki.gd) 覆盖经营、住宅与首夜动作。
