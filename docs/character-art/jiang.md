# 江岚 · 上层城区的来客

[角色索引](README.md#人物索引) · [原尺寸](../jiang/side-1.png) · [四倍站姿](../jiang/side-4.png) · [透明全身四姿](../jiang/scenes/transparent.png) · [表情试演](expressions.html#jiang) · [演出实录](../jiang/scenes)

![江岚站立、查看手腕、问周五能否再来和向左走](../jiang/scenes/lineup.png)

## 当前版本

| 项目 | 记录 |
|---|---|
| 身份 | 江岚，稳定 ID `jiang`。周二第二位客人，首夜席位键 `amber`。门外先出现剪影，收店后可见终端头像 |
| 版本与依据 | 2026-12-20，V1，基线 `bb7778a`。作者本次文字卡、[首夜原文与分支](../../assets/story/tuesday.json)、[人物资料](../CHARACTERS.md)。本次没有另附江岚立绘，比例参照陆闻与林澄的游戏实录 |
| 作者指定 | 约 34 岁的东亚女性，上层城区大型企业的管理人员。理性、礼貌、克制，对陌生环境稍拘谨，对没见过的事会好奇 |
| 本版选用 | 黑色中长发束成整齐的低马尾。蓝灰长外套、浅灰衬衫、深炭灰长裤和平底皮鞋。左腕小终端，右手折合自洁伞。没有企业徽标、夸张鞋跟或成片发光装饰 |
| 范围 | 只画现有餐馆横向视角、玻璃门和终端裁切。周五询问保留原文，没有为她安排新来访、街区或住所剧情。出场以[实际身份](../../counter/saeki.gd)为准 |
| 评价 | 技术检查已通过。待作者看[落座](../jiang/scenes/seat.gif)、[吃第一口](../jiang/scenes/taste.gif)和[出门前的语气](../jiang/scenes/friday.gif)。后续请先核对这些片段和作者最新反馈 |

## 画面判断

在吧台暖光下先看整齐的发尾、挺直的长驳领和露出的一小块浅灰衬衫。亮面顺着衣料的裁线走，金属色只留给发扣、袖边、鞋面和伞柄。和林澄的松发髻、磨白的医疗外套相比，江岚的衣物整齐，站姿端正。手腕终端显示灰色等待图标，出门才亮起来。转身后保持人物自身左右，远侧的手可被衣摆挡住。

![六段实机对白与反应](../jiang/scenes/acting.gif)

上排从左到右为问访客网络、核对腕机、发现鸡蛋仍是液体。下排为忍不住笑、烫到嘴、问周五能不能再来。每格截取实机同一段演出的前 39 个仿真帧，便于对比第一反应。[定格对照](../jiang/scenes/acting.png)和[36 种表情](../jiang/scenes/poses.png)可放大检查眼神。持续阅读时，单次动作停在睁眼尾帧。

- 门口的问句先保持礼貌。看营养方案时左腕抬到视线下，眼神从看人转为看数值。
- 见到生鸡蛋，眼神跟着食物走。碰破蛋黄后先试图用勺子拦住，再低头笑，随后夹起第一口面。被烫到时抬手、短促吸气。
- 结账时试腕机，摸口袋，收回手。准备离开时先整理外套，问“周五……可以来吗？”时手靠近领口，停一下才抬眼。

## 源稿和接入位置

[可编辑 Aseprite](../../assets/aseprite/jiang/side.aseprite) · [原始帧表](../../assets/aseprite/jiang/side.json) · [透明图集](../../assets/characters/jiang/side.png) · [桶中伞](../../assets/characters/jiang/umbrella.png) · [运行时映射](../../assets/characters/jiang/atlas.json) · [绘制](../../assets/aseprite/jiang/side.lua) · [脸](../../assets/aseprite/jiang/face.lua) · [表演](../../assets/aseprite/jiang/acting.lua) · [色板](../../assets/aseprite/jiang/palette.lua)

源稿 17 层，945 帧，138 个标签。80×88 透明格，行优先，24 列 40 行，图集 1920×3520，末行留空 15 格。身高约 79 像素，约 4 头身。图层分离双腿、前后手臂、发尾、头发、五官、外套、终端、手、伞、水滴和餐具。Godot 无损导入，人物最近邻采样。只在游戏内画地影、食物、提示和玻璃色。

| 场景和入口 | 基准与遮挡 |
|---|---|
| [首夜角色选择](../../counter/person.gd)与[播放](../../counter/jiang.gd) | Stage 放大 3 倍，Diners 在吧台前。格内原点 (40,4)，足底 (40,83)，椅面 (40,53)。店内节点 y=90，足底 y=169，坐稳后椅面 y=139、脚踏 y=158。手中餐具随人物，碗从相对位置 (-27,12) 绘制一次，接触点约 (-20,20) |
| [门窗和伞桶](../../assets/maps/diner/props.gd) | 玻璃后以 (32,69) 为原点单独着色。进店后角色从 (28,86) 走到 (56,90)，折返停在 (55,90)。右手握伞时平常相对位置约 (-13,40)，放下最后一帧为 (+21,41)。桶中伞由最后持有帧的独立层裁出 9×28，落在 (73,125) |
| [私人终端](../../home/device.gd) | 依据[联系人目录](../../assets/story/saeki.json)的身份与发言人裁切同一套空手站姿，52×52 窗口，最近邻放大 2 倍，向右偏 5 像素容纳发尾。联系人和两条江岚发言均核对 |

## 已接入动作与实机证据

事件号仅供回到本版剧本取景。接入读取现有动作、人物身份、发言状态、`expressions` 和 `gestures`。表内“单次”表示播完停留或切至当下状态，翻页或新的移动可提前切走。暂停会冻结动作。

| 场景 | 实际触发点 | 动作标签与帧数 | 退出条件 | 证据 |
|---|---|---|---|---|
| 玻璃外 | 134 `outside`，先看店里再看腕机 | `window_right` 10 单次 | 进门清除窗外人物 | [雨窗](../jiang/scenes/outside.png) |
| 进门 | 140 `enter amber`，持伞走到门内；142、143 腕机失联，伞停止甩水 | `loaded_right` 16、`drain_right` 7 循环，`signal_right` 8、`ceiling_right` 7 单次 | 到达转站立，翻页后停止对应手势 | [进店](../jiang/scenes/entry.gif) · [腕机](../jiang/scenes/signal.png) |
| 站姿 | 门边持伞、空手交谈、联系人 | `carry_right` 3、`greet_right` 4、`idle_right` 3、`chat_right` 4 循环 | 指定表演、拿放、走动或关闭面板 | [询问](../jiang/scenes/ask.png) · [联系人](../jiang/scenes/jiang-device.png) |
| 放伞 | 155 `stow` | `stow_right` 21 单次，前 13 帧在手 | 第 14 帧交给场景，扶桶，空手看座位 | [交接](../jiang/scenes/stow.gif) · [放稳](../jiang/scenes/parked.png) |
| 入座 | 159 `seat amber`，从 x=56 走至 134 | `walk_right` 16 循环，`sit_right` 22 单次，1015 毫秒 | 到达后直接接最后支撑脚，远脚 11～16 帧上脚踏，近脚 17～22 帧跟上 | [连走带坐](../jiang/scenes/seat.gif) |
| 点餐 | 坐稳、普通说话、167 与 169 念读数值 | `wait_right` 4、`speak_right` 4 循环，`readout_right` 6、`numbers_right` 6 单次 | 翻页按新提示、说话人和用餐状态重选 | [坐稳](../jiang/scenes/seated.png) · [核对](../jiang/scenes/wrist.png) |
| 表情 | 本人说话或他人说话、旁白 | 18 种说话和 18 种反应，每种坐姿、站姿、持伞各 6 帧。倾听、打量、观察循环，其余单次 | 同提示再次播放从头开始。行走、落座、起身和指定动作优先 | [鸡蛋](../jiang/scenes/egg.png) · [试演](expressions.html#jiang) |
| 用餐 | 218 递餐完成，227 `bite`，229 烫口，231、236 继续吃喝 | `poke_right` 15、`laugh_right` 6、`hot_right` 6、`sip_right` 11 单次，`eat_right` 10 循环，3700 毫秒 | 227 先轻笑再夹面。交接未完成不动筷，`finish` 收碗 | [蛋黄](../jiang/scenes/yolk.gif) · [勺子](../jiang/scenes/spoon.png) · [第一口](../jiang/scenes/taste.gif) · [烫口](../jiang/scenes/hot.png) |
| 试付款 | 266 `till`，271 摸兜，293 收终端 | `rise_right` 17 单次 730 毫秒，`pay_right` 8、`pocket_right` 8、`putaway_right` 8 单次 | 双脚先后回地再站起。仍按原分支记账，演出不触发收款 | [起身](../jiang/scenes/rise.gif) · [付款](../jiang/scenes/pay.png) |
| 折返 | 306 `door amber`，到桶前转身取伞 | `walk_left` 16 循环，`pivot_right` 5、`fetch_right` 21 单次 | 转身 250 毫秒，第 9 帧取回伞，恢复持伞 | [走回门边](../jiang/scenes/fetch.gif) |
| 道别 | 313 整外套，314 询问周五 | `smooth_right` 9、`rain_hope_right` 6 单次 | 翻页进入下一反应 | [原速](../jiang/scenes/friday.gif) · [中文](../jiang/scenes/friday-ask.png) · [英文](../jiang/scenes/friday-en.png) |
| 离场 | 317 `exit amber`，门外恢复信号，320 看通知 | `leave_left` 16 循环，`online_left` 9 单次 | 到 x=18 按原信号释放，321 门铃后清掉窗外人，桶内无伞 | [离开步态](../jiang/side-leave_left.gif) · [恢复信号](../jiang/scenes/online.gif) · [空位](../jiang/scenes/exit.png) |

步态按每秒 85 个逻辑像素、完整步幅 52 像素和实际位移播放。预览 GIF 使用源稿时间，场景 GIF 使用 Godot 固定 30 Hz 采集。`idle_left` 是对向站姿参考，当前折返直接转身取伞，没有独立的停留事件。默认对话动作是未标注时的回退。不能用图集标签数代替实机事件数。

## 写稿和续玩

[表情说明](expressions.md)列出 36 个提示和适用语境，按[词表](../../assets/characters/expressions.json)与[动作配置](../../assets/aseprite/jiang/acting.json)展开为 108 组。首夜 62 个表情提示覆盖 33 种，另有 17 个动作提示，227 同时使用两项，合计涉及 78 条事件。认同、倾听、失落可在试演页选用，目前没有分配给原稿。用基线比对，去掉江岚新增的两个字段项后，原 353 条事件、分支、中英文和顺序全部相同。

翻页时按手中伞层决定当帧归属。按继续时只重建已选择分支的已完成交接，恢复在门边的对应位置。收取伞本句直接显示交接结果。起身后读档恢复站姿，付款演出不修改账目。原存档结构不变。下一次若调整事件顺序，先检查电脑摘记、测试取景点和旧存档游标。

## 复现与验收

工程根目录重导已保存的源稿。新建或修改表情后更新试演索引。`-RebuildSource` 会覆盖同名源稿，使用前先另存手修。

```powershell
.\assets\aseprite\export.ps1 -Character jiang
python tools\check_expressions.py --refresh
```

按[隔离流程](../TESTING.md)建好副本和独立用户目录后运行[江岚专项](../../tests/jiang.gd)。需要复拍时使用下列命令，`--steps` 可省略以减少磁盘用量。

```powershell
New-Item -ItemType Directory -Path "$qa\shots-J","$qa\steps-J"
& $g --path "$qa\project" --resolution 1152x648 --audio-driver Dummy --fixed-fps 30 --disable-vsync --quit-after 30000 res://tests/jiang.tscn -- --route=A "--capture=$qa\shots-J" "--steps=$qa\steps-J" 2>&1 | Tee-Object "$qa\jiang.log"
```

| 2026-12-20 验收 | 结果 |
|---|---|
| Aseprite 1.3.18.7 | 重开分层稿与普通重导通过。核对所有帧的图像、透明边界、方向、标签、毫秒和支点。另对照江岚 25、林澄 16、陆闻 38 个源稿、配置和输出文件，二进制逐字节一致，JSON 忽略换行差异 |
| Godot 4.8 Steam | 隔离工程导入通过。A 中文 1152×648、B 英文 1280×720 图形实测，另跑 B、C 无窗口测试。三线分别检查 61、64、65 个在场提示，`SAEKI_PASS` 733、733、740。核对暂停、145、155、169、222、266、306、314 续玩、终端、三日轮换及回看 |
| 动作专项 | 108 组表情，30/60/120 Hz 两向步态、进出座，收取伞 240 个快速翻页时点。故意给错来路、交接帧与眼白检查阈值，隔离重导均拒绝 |
| 续写试验 | 独立副本插六条临时事件，复用同一编号、交换两句、重复“认同”、穿插听者与未选分支。A 英文实际多播 4 个指定反应，`SAEKI_PASS A 742`。误把“失落”用作说话表情时检查脚本拒绝 |
| 其他回归 | 三条首夜常规路线、陆闻步态与三条表情路线、林澄、旧章五路线及跨进程续玩、旧吧台与续玩、三天营业、键盘及鼠标路径均通过。正式复测日志未见错误或警告 |
| 交付边界 | 仅涉及角色与制作工具。测试使用隔离用户目录。未另做 Windows 或 Web 发行构建，未代填作者试玩意见 |

## 修订记录

V1 在实机检查后分配了进门的 4 像素落差，增加 5 帧转向，交接改读真实伞层。工具补了来路校验、跨循环眨眼检查、单次尾帧检查和表情代表帧表保护。下次先查[验收清单](preflight.md)和[案例 12、13](cases.md)。
