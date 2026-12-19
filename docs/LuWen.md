# 陆闻 V3 · 动作与场景

[角色制作档案](character-art/README.md) · [初版与修订版对照](character-art/cases.md) · [首夜人物](CHARACTERS.md)

**当前参考为 V3 步态修订版 `b9449c5`。** 作者同意沿用修订后的动作方案。初版按《层间食堂》角色卡与美术规范的文字设定制作，未取得细节图和简化图，造型仍可调整。下列美术设定的确认范围与正式剧本分开记录。

## 角色识别与反馈

| 项目 | 当前做法 |
|---|---|
| 身份 | 主线 ID `player`，场景角色 `cook`，美术目录 `luwen`。显示名可由玩家修改 |
| 第一眼 | 设定约 30 岁，偏瘦，黑色短碎发，眼神略倦，肩膀放松。先看出他刚接手餐馆 |
| 近看 | 保留自然耳廓。候选稿将细接缝、两枚触点、颈侧嵌入接口和黑屏腕机放在人物自身左侧。用来提示过往经历，具体履历待作者核定 |
| 缩小取舍 | 保留黑发、蓝肩和棕围裙。背面画系带，可见侧留一点青色。避开旧头带、耳机、发光袖标与整条机械臂 |
| 取色示例 | [本角色色板](../tools/aseprite/luwen/palette.lua)中的轮廓 `#141421`、衬衫 `#243D5C`、围裙 `#764133`、便装 `#689291` 和接口 `#62DED6`。其他人物另定配色 |

| 版本 | 反馈与决定 | 可核对的结果 |
|---|---|---|
| `72667bb` 初版 | 作者建议在家脱下工作服。保留可识别的脸、发型与腕机 | [营业](luwen/scenes/door.png)和[居家](luwen/scenes/home.png)采用不同服装 |
| `b9449c5` 修订 | 作者指出走路不协调。重画步态、摆臂和躯干朝向，保留其他动作。作者同意后续沿用该方案 | [原速往返](luwen/scenes/home-walk.gif)和[错误案例](character-art/cases.md)。下方验收结果对应此版 |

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

- 横向每个方向从 6 帧改为 16 帧，左右脚相隔 8 帧。脚跟先落，重心移过支撑脚后脚尖离地。肩膀随步伐轻转，远臂置于身体后方，手腕摆幅收小。工作装、居家服与持盘动作共用[步法](../tools/aseprite/luwen/gait.lua)。另有[工作装右行](luwen/side-walk_right.gif)和[便装左行](luwen/home-walk_left.gif)。
- 角色移动 64 个场景像素走完一周期，每移动 4 像素换一帧。游戏按真实位移播放，在每秒 113 像素时约 0.57 秒一个周期。源稿和原地 GIF 每帧 40 毫秒，便于看清姿势。街区四向小人仍用每方向 4 帧，按场景速度 200 和周期距离 80 播放，头发与脸同起同落。
- 将旧提交 `72667bb` 的源稿交给新检查，复现了近侧手腕突跳、持盘头部跳动和街区五官错位。新版 10 个行走片段通过校验。其余 71 帧的像素和时长与旧版逐帧一致。详见[后续角色检查方法](../tools/aseprite/README.md#行走动作的制作与检查)。

## 现有出场与遮挡

| 实例与身份 | 绘制与原点 | 动作来源与退出 |
|---|---|---|
| `counter/block → street → daytime` 及旧 `nighttime` 的 Player | `player.tscn` 的 Sprite2D，16×20 居中，2 倍，脚底在中心下 18 像素，提示在上层 | 键盘与寻路共用实际位移。到达、禁用、阻挡时停步 |
| `room → chapter_room → house → saeki / daily`，Staff 中的 cook，档案 player | `person.gd` 节点 (217,56) 起，Stage 3 倍。头顶附近为原点，鞋底 y=79，台面局部 y=53。身体在 Counter 后，前手与托盘在台面上、Diners 后 | 对话随字幕，移动沿用 move_to 与 reached。经营动作读取成功事件和托盘。首夜读取舞台提示与实际位置 |
| `appointment` 的 Cook，`door` 的 cook | 赴约 3 倍，仍在台后。门外 (405,368)，2.7 倍全身 | 迎接走到 200 后转听回忆。门外看右侧 |
| `home → apartment` 的 Cook | Room 3 倍，头顶 y=90，落脚 y=169 | A/D 或目标移动，抵达后随照片、收音机和电脑面板进入与退出交互 |
| `home/device.gd` 对话记录中发言人 cook | 52×52 裁切，复用同一人物头肩，不影响其他联系人 | 随记录创建、关闭 |

## 源稿与导出

三个视角共 **183 帧、37 个标签**。每个源稿都保留图层、帧标签与毫秒时长。左右方向分别绘制头发与义体细节。只制作陆闻现有的站立及移动动作，坐姿和进食继续由顾客负责。

| 可编辑源稿 | 格子与原点 | 图集与帧表 | 预览 |
|---|---|---|---|
| [street](../tools/aseprite/luwen/street.aseprite) · 7 层 20 帧 8 标签 | 16×20，(8,10)，脚底 (8,18) | [64×100](../assets/characters/luwen/street.png) 四列下、上、左、右，首行待机、下四行行走。[JSON](../tools/aseprite/luwen/street.json) | [原尺寸](luwen/street-1.png) · [4 倍](luwen/street-4.png) · [右行](luwen/street-walk_right.gif) |
| [side](../tools/aseprite/luwen/side.aseprite) · 13 层 116 帧 22 标签 | 64×88，(32,4)，脚底 (32,83) | [768×880](../assets/characters/luwen/side.png) 每行 12 格，末尾 4 个透明格不索引。[背层](../assets/characters/luwen/side-back.png) · [前层](../assets/characters/luwen/side-front.png) · [JSON](../tools/aseprite/luwen/side.json) | [原尺寸](luwen/side-1.png) · [4 倍](luwen/side-4.png) · [行走](luwen/side-walk_left.gif) |
| [home](../tools/aseprite/luwen/home.aseprite) · 10 层 47 帧 7 标签 | 64×88，(32,4)，脚底 (32,83) | [512×528](../assets/characters/luwen/home.png) 每行 8 格，最后 1 个透明格不索引。[JSON](../tools/aseprite/luwen/home.json) | [原尺寸](luwen/home-1.png) · [4 倍](luwen/home-4.png) · [行走](luwen/home-walk_right.gif) |

横向站姿高约 80 像素、头高 19 像素，约 4.21 头身。采用 64 像素格宽给递盘和键盘伸手留边。切葱接触点在舞台 (204,107)，敲台在 (218,109)。持盘相对原点为 (±14,34)，递盘前三帧依次为 (−14,34)、(−18,30)、(−22,33)，第四帧松手。面向与步幅均在[运行时映射](../restaurant/luwen.json)中。手臂和托盘在需要时分层，菜品、对话气泡、高亮和蒸汽仍由场景绘制。

## 已接入动作及实机证据

表中方向共用的帧数按每个方向计算。除注明单次外均循环或保持。动作切换只更新显示，暂停时冻结。移动打断单次动作时按当前位移与托盘回到相应步态。读档从现有位置、舞台状态和托盘恢复，动画不写入存档、不再次执行交易。

| 场景 | 实际触发点 | 标签与帧数 | 退出条件 | 证据 |
|---|---|---|---|---|
| 街区和旧顶视 | 键盘或点击后的实际位移 | 四向 `idle` 1、`walk` 4 | 停步、禁用或受阻保留方向。右向帧号模 4 为 3 | [街区](luwen/scenes/street.png) · 专项方向与提示检查 |
| 门外、吧台、赴约、追到门口与折返 | `move_to`、实际横向位移 | 左右 `walk` 16、`idle` 3 | 到达沿用原信号。相同方向连续下达移动不重启 | [门外](luwen/scenes/door.png) · [赴约](luwen/scenes/lin-memory.png) · 主线 B 追出 |
| 对话 | `speaking`，或有字幕且朝向对方 | 左右 `talk` 3、`listen` 2 | 字幕消失、行走或场景动作接管 | [对话](luwen/scenes/talk.png) |
| 首夜切葱 | `chop` 有效、无 `box` 且站在 217 | `chop_left` 4 | 离开位置或收起案板时停止，原道具层只留葱 | [切葱](luwen/scenes/chop.png) · 节点 42 |
| 首夜敲台 | `tap` 生效并抵达 210 | `tap_right` 4 | `stop` 或离开即停 | [敲台](luwen/scenes/tap.png) · [GIF](luwen/side-tap_right.gif) · 节点 383、385 |
| 灶台 | `shift.start` 成功、`try_heat_timing` 成功 | `cook_start_right` 4、`heat_right` 3，单次 | 结束或移动。开面板、无效菜谱均不启动 | [开工](luwen/scenes/start.png) · [火候](luwen/scenes/heat-action.png) |
| 取餐 | `shift.collect` 成功 | `pickup_left` 3，单次 | 完成后持盘，移动可提前切换。出锅本身不取餐 | [取餐](luwen/scenes/pickup.png) |
| 持盘和对话 | `shift.tray` 非空，叠加移动和对话 | 左右 `carry_idle` 2、`carry_walk` 16、`carry_talk` 3、`carry_listen` 2 | 交付成功后退出。误送、对话、暂停与续玩保留 | [行走](luwen/scenes/carry.png) · [续玩](luwen/scenes/resumed.png) · [发言](luwen/scenes/tray-talk.png) · [误送](luwen/scenes/wrong.png) |
| 上菜 | `_arrived` 内 `shift.serve` 成功 | `serve_left` 4，单次 | 顾客立即进入 EAT，餐品显示等手松开后交接。移动中断则立即移交 | [递盘](luwen/scenes/serve.png) · [交接后](luwen/scenes/served.png) · [空盘动作](luwen/side-serve_left.gif) |
| 住所 | 新旧住所创建便装形象，A/D 或点击移动 | 左右 `idle` 3、`walk` 16 | 停步保持朝向，床保留原交互 | [居家](luwen/scenes/home.png) · 连续移动检查 |
| 住所物件 | 抵达照片、收音机或电脑后打开相应面板 | `inspect_photo_left`、`inspect_left`、`use_pc_right` 各 3 | 面板关闭恢复待机 | [照片](luwen/scenes/photo.png) · [收音机](luwen/scenes/radio.png) · [旧版电脑](luwen/scenes/pc.png) · [打字](luwen/home-use_pc_right.gif) |
| 主线终端 | 打开电脑，创建 `cook` 的聊天头像 | 场景打字 3，头像复用工作装待机 3 | 关闭后停止打字 | [终端与头像](luwen/scenes/device.png) · 主线面板遮住场景人物，另有动作进入和退出断言 |

## 复现与验收

在项目根目录运行以下命令即可从已保存的源稿重导。绘制代码重建会覆盖同名源稿，操作前请阅读[工具说明](../tools/aseprite/README.md)。

```powershell
.\tools\aseprite\export.ps1 -Character luwen
```

- [导出脚本](../tools/aseprite/export.ps1) 调用 Aseprite 1.3.18.7 官方 CLI 和 Lua。独立重新打开三份源稿，逐像素核对图集、前后层合成、透明边缘、空帧、同标签重复帧、方向、时长、锚点和落脚线。不同动作的静止起始帧允许相同。重导前后 31 份源稿、配置、帧数据、图集和预览 SHA-256 一致。12 个角色 GIF 的帧数与标签吻合。
- Godot 4.8 在隔离工程和独立用户目录中重新导入。复制当前工作树时包含新增文件。按 [TESTING](TESTING.md) 运行图形版 A 线及 [luwen 专项](../tests/luwen.gd)，保存 [20 张 1152×648 截图](luwen/scenes)。模拟输入验证了从炒锅到错误交付再到正确交付的完整过程、持盘存读、暂停恢复和重复下达移动。整套回归未发现脚本错误或警告。
- 结果来自自动化与实机截图抽查。没有进行全程人工游玩、音频测量或发行包构建。

| 测试 | 通过结果 |
|---|---|
| `luwen` | 图形及无界面各 73 项，`LUWEN_PASS` |
| `saeki` | A 148、B 英文 146、C 147，均到 `SAEKI_PASS`。在原检查上新增了切葱、敲台、收手、打开和关闭终端 5 项 |
| `chapter` | accept 64、refuse 61、decline 62、later 63、defer 71。跨进程保存 43、恢复 22 |
| `counter_story` | 62，另跑存档 62、跨进程恢复 15 |
| `restaurant_smoke`、`pointer_shift`、`first_shift` | 142、81、普通与慢节奏均有通过标记 |
| `daytime_test`、`nighttime_test` | 各启动 240 帧，只有入口检查，无断言 |

按 [TESTING](TESTING.md) 配置隔离副本、导入并定义 `Invoke-BarStoryTest` 后，可额外执行以下两条专项测试。

```powershell
Invoke-BarStoryTest luwen luwen
New-Item -ItemType Directory -Path "$qa\shots-luwen" -Force | Out-Null
& $g --path "$qa\project" --resolution 1152x648 --audio-driver Dummy --disable-vsync --fixed-fps 30 --quit-after 30000 res://tests/luwen.tscn -- "--capture=$qa\shots-luwen" "--walk-capture=$qa\shots-luwen" 2>&1 | Tee-Object "$qa\gui-luwen.log"
```

`--walk-capture` 指向一个已存在的独立文件夹，产生 `step-000.png` 起的逐帧截图。不需要每帧截图时可以省略该参数。专项测试还以每秒 30、60、120 帧的时间步长模拟六个横向行走片段，核对停止推进、完整步态和过循环点时的帧序号。

## 接入文件

- 街区使用 [player.tscn](../player.tscn)、[player.gd](../player.gd)。通用帧序列和时间计算在 [restaurant/pixel_track.gd](../restaurant/pixel_track.gd)。
- 横向角色在 [person.gd](../counter/person.gd) 选择身份，[luwen.gd](../counter/luwen.gd) 处理动作，[room.gd](../counter/room.gd) 对接经营和绘制层。[saeki.gd](../counter/saeki.gd)、[props.gd](../counter/props.gd)、[appointment.gd](../counter/appointment.gd) 传递剧情状态并移除重复刀具和手指。
- 住所使用 [home.gd](../home/home.gd)、[apartment.gd](../home/apartment.gd) 和 [device.gd](../home/device.gd)。[luwen.tscn](../tests/luwen.tscn) 与 [saeki.gd 测试](../tests/saeki.gd) 覆盖经营、住宅与首夜动作。
