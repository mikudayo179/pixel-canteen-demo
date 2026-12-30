# Aseprite 角色工具

[角色制作速查](../../docs/character-art/start.md) · [复用主线角色短表](#主线角色短表) · [五人批量导出](#从六个角到末班车)

在项目根目录打开 PowerShell。默认命令保留所有分层手修，从已保存的源稿导出各视角的 PNG、帧数据、运行时映射和预览，并在独立的 Aseprite 进程中重新打开源稿做像素核对。运行游戏只需要 Godot 资源。

```powershell
.\assets\aseprite\export.ps1 -Character luwen
```

已测 Aseprite 1.3.18.7 x64、Lua 5.4、API 42。脚本默认检查本机 Steam 安装路径，然后查找 PATH，可用 `-Aseprite 'C:\路径\Aseprite.exe'` 指定程序。无需插件。切换角色前先检查下列同名输出路径，避免与已有资源重名。

| 路径 | 内容 |
|---|---|
| `assets/aseprite/<id>/` | `config.json`、每个视角的可编辑 `.aseprite` 及 CLI 直接导出的同名 `.json`。另有选用的 Lua 绘制模块 |
| `assets/characters/<id>/` | 未裁切 RGBA 图集，可选择额外导出前景与背层 |
| `assets/characters/<id>/atlas.json` | 根据当前导出帧矩形和时间计算的动作、事件、方向与锚点，与该人物的 PNG 一起导出 |
| `docs/<id>/` | 首帧 1 倍与 4 倍 PNG、指定标签的 4 倍 GIF。游戏截图由测试单独采集 |

## 白天固定站位

[摊主与街坊](../../docs/character-art/street-people.md)共用单向 `street` 帧表。照着[摊主配置](seller/config.json)或[街坊配置](neighbor/config.json)新建目录。固定视角给每个动作填 `dir`，让事件名直接对应游戏动作。设置 `origin`、支撑线 `foot`、瞳孔专色和道具可见标签。按真实场景比例核对脚底或台沿。运行时用 [street_actor.gd](../../restaurant/street_actor.gd) 播放，人物各自接游戏事件。只有移动人物才需要四向走路。

## 批量重导普通食客

```powershell
powershell.exe -NoProfile -ExecutionPolicy Bypass -File .\assets\aseprite\export-diners.ps1
powershell.exe -NoProfile -ExecutionPolicy Bypass -File .\assets\aseprite\export.ps1 -Character guest_green
```

第一条按 `assets/story/saeki.json` 的 `guests` 逐人调用原导出器，读取已保存的分层母版，再用 `diners/lineup.lua` 生成[同尺度对照图](../../docs/diners/lineup.png)。第二条只重导绿夹克。批量入口不提供覆盖源稿的开关。

- `read_view.lua` 通过 `side.diner` 启用 `diners/motion.lua` 的动作表。角色自己的 `palette.lua` 和 `side.lua` 负责颜色、头脸、肩线与饰物，`diners/rig.lua` 复用承重、收脚、交谈和餐具轨迹。坐下末帧与起身首帧必须与本人的等待姿势一致。
- `check_stool.lua` 支持一组进店距离。`check_meal.lua` 从源稿检查夹菜、送入口中和两手端碗。新增端碗片段要声明 `sip_check` 的起止、接触帧及两手图层。`front` 指碗是否绘制在手前面。前景碗还要核对碗下露出的指节。
- [第六人添加步骤与实机验收](../../docs/character-art/diners.md)。另有可选的 `diners/preview-service.ps1`，用本机 FFmpeg 拼排测试场景的原速录屏。导出角色和运行游戏不依赖 FFmpeg。

## 新角色

1. 用稳定身份创建独立目录，如 `assets/aseprite/cook_demo/`。复制并精简 [陆闻配置](luwen/config.json)，仅保留实际要用的视角。ID 使用小写英文字母开头，后面可用小写字母、数字和下划线。
2. 每个视角以文件名为键。指定格宽高 `width/height`、原点和落脚基线坐标 `origin/foot`、方向顺序 `dirs`。按行排时 `order=rows`、`span` 为列数，按列排时 `order=columns`、`span` 为行数。需要台面分层时，`front` 填写源稿中绘在台面上的图层名。前层合成必须与整图一致。
3. 在 `clips` 中写标签前缀和事件 `when`。默认对每个方向建立 `动作_方向` 标签，指定 `dir` 后只建该方向，事件也不再追加方向。每帧对应一个 `ms` 数字。它设定生成时长与帧数，手修后以源稿的实际逐帧时长为准。增加或删减帧时同步修改数组长度。默认循环，单次动作设 `once=true`。行走用 `stride` 指定整个周期的实际移动距离。将要导出 GIF 的完整标签填入 `preview`。
4. `grip` 为每帧握持点相对原点的偏移，按左向填写，右向自动反转横坐标。`release` 为松手的首个帧索引，从 0 计，之前的每帧各给一个握持点。`contact` 为特定方向的接触点偏移。不要把菜、提示或灯光画进人物。
5. 手工绘制时，给每个视角提供同名原生 RGB 源稿，使用前进标签覆盖所有帧，每个动作单独成段。保存后执行默认命令，将 `-Character` 改为新 ID。工具会检查源稿、图集、透明边界、落脚、重复帧、帧格、层合成和标签覆盖。坐姿可参考下方林澄的配置。其他离地动作需按实际接触方式校验。
6. 在隔离工程导入，确认使用最近邻与无损导入，保留新 PNG 的 `.import`。参考 [陆闻接入](../../docs/LuWen.md) 选择真实触发事件。新 NPC 按稳定的 `profile.id` 选择资源。脚本不会把新角色自动绑定到现有客人或改动剧情。

## 行走动作的制作与检查

先画左右脚各迈一步的完整循环，安排脚跟着地、承重、双腿交错、后跟抬起、脚尖蹬离和向前摆腿。近腿向前时近臂向后，远臂从躯干背面摆动。保持肩膀和髋部的转动相反。手端托盘时单独固定托盘与双手，步态仍由腿部承担。可参考[陆闻的分解动作](luwen/gait.lua)。

1. 按场景实例上的实际速度估算步频，核对实例对脚本默认值的覆盖。`stride` 是一个双步周期的移动距离。`entry` 是起步帧的零基索引，选双脚靠近的经过姿势。用同一帧开始每次绘制会让行走原地打颤，播放时只在切换动作时初始化。
2. 在行走片段指定 `gait` 后，每次重导都会运行 [check_walk.lua](check_walk.lua)。脚底、手掌和头顶的坐标直接取自重新打开的分层源稿，手修后也会检查。默认图层名不同的角色可以在视角的 `gait_layers` 中把下表的名称映射到自己的图层。

| `gait` | 使用图层 | 检查内容 |
|---|---|---|
| `walk` | `Near leg`、`Far leg`、`Hair`、`Near arm`、`Back swing` | 两脚每周期各接地一次并错开半个周期，支撑阶段的鞋底与位移相抵，摆臂和同侧腿反向，远臂位于身体后方，头部与手腕在循环接缝也连续 |
| `carry` | 两腿、头发、`Tools` | 同样检查双腿与头顶。检查托盘底边中心和握持点。整段握持点不变时用 `hold` 填一个左向坐标 |
| `luggage` | 两腿、头发、两臂、`Hands`、`Cooler` | 右手提箱时检查空手侧摆臂、箱底稳定和掌心与提手的像素重合。翻面后持箱臂由近变远。左手提物需对应调整检查侧 |
| `street` | `Face`、`Hair` | 正面和侧面检查五官与头发的上下间距。背面没有脸，仍执行通用落脚和透明度检查 |

3. 平脚支撑时，鞋底在相邻两帧间的反向移动应接近 `stride × 当前帧时长 / 整个周期时长`，容许 1 像素取整差。脚跟和脚尖转动时检查两帧在地面上有共同接触点。使用偶数帧，从两侧各自的完整图层测量，避免前腿遮住后腿造成误判。
4. 在实机场景查看原速连续往返，再逐帧看起步、落脚、肩肘、换向、停步和首尾衔接。拿一份旧错误动作反测，确认新检查确实会拒绝它。自动检查无法判断人物气质、动作是否松弛或道具被场景遮住的程度。参见[实机录制方法](../../docs/LuWen.md#复现与验收)。

## 顾客的坐姿和提箱

运行 `.\assets\aseprite\export.ps1 -Character lin` 重导[林澄](../../docs/character-art/lin.md)。[配置](lin/config.json)里的 `seat`、`origin`、`foot` 都是画布上的坐标。设置 `seat` 后，从 `Near leg` 和 `Far leg` 独立测量最低鞋底。没有配置 `support` 的动作仍检查地面。坐姿将 `support` 设为相对原点的脚踏高度，起身或落座可用逐帧数组。鞋底高于地面时还检查椅面支点有像素。这样即使箱子触地，悬空的双脚仍会被发现。

提箱朝右用 `loaded_right`，朝左用 `leave_left`，分别给出 `hold`。校验脚本会从原生图层读出掌心和提手在该点是否都不透明。固定于台面的菜品、蒸汽和交接后的芯片留给场景绘制。顾客层次与道具交接见[案例](../../docs/character-art/cases.md)。

## 落座与起身复用

同一张吧凳可先试用 [stool.lua](stool.lua)。它返回关节坐标和承重阶段，不读姓名、对话、外套或道具。参考[林澄绘制模块](lin/side.lua)里的 `transition`，以原点为基准，正 x 指向角色身后，y 向下。近、远侧按镜头分开。每次取样返回独立表，改动当前角色的取样不会改变共享的原始点。

```lua
local stool_pose = dofile("stool.lua")
local pose = stool_pose(action, n) -- sit 1..22, rise 1..15
local front, back = pose.near, pose.far
-- ankle / sole = shoe x / ground y, knee / bend = knee x / y
-- hand / height = wrist x / y, elbow = elbow x
```

1. **量位置。** 参照人物站立发顶 y=1、地面 79、椅面 51、脚踏 70。先对齐场景的实际停步、支撑侧、腿长和座高。没有脚踏的座椅应重画下肢落点。手、衣摆、视线、转身和重心由人物绘制模块处理。
2. **排节奏。** 从[林澄配置](lin/config.json)取 `sit`、`rise` 的 `ms` 和 `support` 作起点。此例为 910 和 640 毫秒。每帧 `support` 取两只鞋最低点的较大 y，包含鞋尖滚动的高度。不要将放道具、坐下和收脚压成一次整身上下移动。
3. **独立检查。** 需要双脚先后收上脚踏的角色，在同一视角配置下启用 `stool`。下例要求图层 `Hair`、`Near leg`、`Far leg`。限值为相邻帧允许的竖直移动像素数，按体型和采样间隔设定。

```json
{
  "stool": {"sit":"sit_right","rise":"rise_right","rest":"wait_right","rail":70,"head_step":1,"foot_step":2}
}
```

[check_stool.lua](check_stool.lua) 在普通重导时读取重开的分层源稿，检查头部和单脚位移、支撑交接、双脚落点以及坐下末帧和起身首帧与待机首帧的像素匹配。还需在 Godot 看走路最后一步、手与椅面的距离、衣摆遮挡和恢复待机。见[实机对照](../../docs/lin/scenes/seat-review.gif)。

临时物件可按视角配置 `prop_tags`。键为图层名，值为允许且预期出现该道具的标签数组。每个列出的动作至少有一帧该层非空，其他动作全程应为空。这使道具能在收取过程中逐渐遮住或显露。参考林澄的 `Cooler`。使用 [verify.lua](verify.lua) 的旧角色没有这些配置时沿用原检查。

## 比较对白表情

把眉眼、鼻影和嘴角画到独立的 `Expression` 层。可在视角配置中用 `distinct_expressions` 选出需要区分的表情。键是标签名，值是从 1 开始的标签内帧号。林澄使用六个片段的代表帧，其中“咸”选 `taste_right` 第 3 帧，“正好”选 `ease_right` 第 7 帧。

普通重导时，校验读取这些帧的表情图层，去掉透明留白后逐像素比较。整头平移或改变衣袖不会让相同表情通过。留白处理只用于比较，导出格子仍保持原始尺寸。不同人物可以重复自己的习惯表情，只把需要区分的反应放进这一组。校验只能发现完全相同的像素，仍需对照[游戏中的眼神、语气和手势](../../docs/lin/scenes/expressions.gif)。

### 多套服装共享对白动作

陆闻的工作装与居家服在各自视角配置中引用同一份 [acting.json](luwen/acting.json)。`name` 是稳定的动作键，`ms` 逐帧设置生成时长，`poster` 从 1 开始，`loop` 默认关闭。[read_view.lua](read_view.lua)把表演追加在原标签和 `extra` 指定的动作之后，同时为左右朝向生成代表帧索引。修改原动作顺序时另查既有索引。

[acting.lua](luwen/acting.lua)负责眉眼、口型、头肩位置与手臂关键点。衣袖、围裙、腕机和身体仍由各自视角绘制。新增表情时同步[中文词表](../../assets/characters/expressions.json)、动作和时长。重导后从项目根目录运行 `python tools/check_expressions.py --refresh`，复查[试演页](../../docs/character-art/expressions.html)和[游戏里的触发](../../docs/TESTING.md)。只给现有台词换提示时运行 `python tools/check_expressions.py` 即可。

有眼白专用颜色的双眼造型可选配 `eye_check`。校验从最终合成帧读取 `colors` 的不透明像素。陆闻以横向跨度至少 4 像素作为两眼可见的近似判断，连续不可见不得超过 400 毫秒，表情尾帧须睁眼。若修改配色、加眼镜或设计长时间合眼的动作，按实际造型复查这个条件。手工还需看眉毛与瞳孔能否分开、视线是否对准对象。

[preview.lua](preview.lua)每个视角只打开一次源稿来生成全部预览，按标签提取帧后再做最近邻放大。运行时仍使用原尺寸图集和源稿的毫秒时长。GIF 格式的时长精度为 10 毫秒。

## 江岚的三套姿势和伞

在项目根目录运行 `.\assets\aseprite\export.ps1 -Character jiang`。保留 [17 层源稿](jiang/side.aseprite)中的手工修改。改动帧次序或表情词表后再运行 `python tools/check_expressions.py --refresh`。先读[验收清单](../../docs/character-art/preflight.md)，再按人物选用[配置项](jiang/config.json)。

| 配置 | 怎样复用 |
|---|---|
| `poses` 和 `acting` | 在 `acting.json` 里给每个表情写一次时长和代表帧。每套姿势指定名称前缀、朝向、可选脚踏高度与道具层。无前缀组提供比较用的表情，另外两组分别画空手站姿和持伞站姿。[绘制入口](jiang/side.lua)按实际姿势换衣摆、腿和手臂。没有 `poses` 的陆闻仍按衣服和方向展开 |
| `eye_check` | 江岚两种眼白的色值见[色板](jiang/palette.lua)，最大连续不可见时间 390 毫秒。循环首尾相接计算。开启 `open_end` 后还检查所有单次动作尾帧。校验不能判断视线和情感，仍需查看实机 |
| `gait` 选 `umbrella` | 检查握伞点附近的手与伞、伞尖的相邻高度、空手侧与腿的反向摆动。按角色自身左右分别绘制。其他负重方式先重测握点 |
| `stool.approach` | 填实际行走动作、标签、距离和速度。[检查脚本](check_stool.lua)按步幅、起步相位、时长和 30、60、120 Hz 还原到达前最后一帧，与落座起始帧比较发顶、两脚高度和支撑侧。江岚 78 px、85 px/s。改门或凳子的位置后重测 |
| `detached` | 场景物件写明独立图层、放下标签 `tag`、最后持有帧 `step`（从 1 起算）、画布上的 `rect` 和可选取回标签 `pickup`。放下和取回各只允许一次交接。校验将该层每帧的有无写入 `clip.held`。预览脚本从最后持有帧只取该层导出透明 PNG，另行接到场景绘制 |

在 [read_view.lua](read_view.lua) 里用原生 Lua 表积累代表帧。Aseprite 的 JSON 对象收到空表时会转成数组，后写的字符串键可能丢失。必须验证表中有可比较的帧。新人物接入时还需给 [Godot](../../counter/jiang.gd) 和[试演索引](../../tools/check_expressions.py)设置实际的姿势选择规则。

## 陶叔的拖箱、义手和餐盒

在根目录运行 `.\assets\aseprite\export.ps1 -Character tao`。先看[角色档案](../../docs/character-art/tao.md)、[配置](tao/config.json)和[实机对照](../../docs/tao/scenes/handoff.png)。重导读取现有 [22 层源稿](tao/side.aseprite)，按需运行 `python tools/check_expressions.py --refresh`。

| 配置 | 怎样复用 |
|---|---|
| `gait` 选 `tow` | 将箱轮和拉杆画在 Case，拉杆手掌画在 Palm。按帧填握点 `grip`，朝右时导出会换算横坐标。[步态检查](check_walk.lua)检查相邻腕部位置、箱轮落地和握点附近两层都有像素。空手侧仍需反向摆臂 |
| `visible_details` | 按标签、分层名称填写最低可见像素数。每帧把该层的非透明像素与合成结果逐点对色，关键姿势过度遮挡会报错。重色可能产生误判，另看场景实录。远近手归属按人物自身左右核对 |
| `detached` 的 `acquired` | 物件开始时藏在袋里。首次看见为第 7 帧，最后手持为第 18 帧。没有 `acquired` 则默认从第 1 帧持有，沿用江岚的伞。放下后导出同一层的独立 PNG。实际交给[场景](../../assets/maps/diner/props.gd)的时间还取决于遮挡关系 |
| `prop`、`release`、`slide` | 用 `prop` 引用 `detached` 的名称。最后手持帧和 `step` 一致。逐帧填写松手后的相对横坐标。首步与上一帧左缘差不超过 2 格，之后保持同向，单步小于物件宽度。校验同时检查裁切范围和独立层的实际像素边界 |
| `bowl` | 逐帧填写相对原点的碗左上角，和动作时长表等长。碗由游戏读取原菜品图标。要检查真实菜品消失和字幕出现之间的时间差 |

## 佐伯的低凳和台面道具

[佐伯修一](../../docs/character-art/shuichi.md)的剧情身份是 `saeki`，导出目录为 `shuichi`。`assets/story/saeki.json` 已经用于故事和联系人。重导角色时，脚本会先检查输出目录里的 atlas.json 是否符合角色帧表结构。

```powershell
powershell.exe -NoProfile -ExecutionPolicy Bypass -File .\assets\aseprite\export.ps1 -Character shuichi
python tools/check_expressions.py --refresh
```

第一条命令读取[分层稿](shuichi/side.aseprite)，按[人物配置](shuichi/config.json)重导并校验。第二条同步[试演页](../../docs/character-art/expressions.html#saeki)。实机截图与连拍由 [Godot 专项](../../tests/shuichi.gd)另行采集。下一位人物按自己的实测位置决定是否使用下列配置。

| 配置 | 作用与检查 |
|---|---|
| `stool.rail` | 以原点计的脚踏高度。佐伯的矮凳没有高脚踏，设为地面 83。双脚分先后在地面挪动，每帧至少一脚支撑。相邻两帧同一鞋底持续着地时，左缘不能滑动。见[起坐检查](check_stool.lua) |
| `rear` | 仅在朝向后方的片段启用，要求合成帧里没有用于眼白的颜色。禁止用于表情。其余方向仍按 `eye_check` 检查停留和眨眼 |
| `detached.sample` | `step` 仍是最后持有帧，另可指定从哪一帧裁下场景物件。打开的账本取合书第 1 帧，最后持有在第 12 帧。抹布直接用第 10 帧。两种帧号都从 1 起算。裁框允许带透明留白，不能截掉不透明像素 |
| `overview` | [预览工具](overview.lua)从重开的源稿读 `poses` 中的标签和帧号，输出透明连图和四倍展示图。可选 `stool` 只在展示图画凳子。`faces` 指定方向，按 `acting.json` 顺序生成代表帧表，站坐复用的表情只列一次 |

## 从绘制代码重建

**以下开关会重写该角色的全部同名源稿。** 只在首次生成或确认手修已经另存后使用。

```powershell
.\assets\aseprite\export.ps1 -Character luwen -RebuildSource
```

`generate.lua` 负责建画布、分层、时长和标签。角色目录提供 `palette.lua` 中的单字符与 RGB 对照，以及每个视角的绘制模块。模块返回图层列表 `layers`、动作次序 `order` 和 `draw(p, action, dir, step, spec)`。帧序号 `step` 从 1 开始，可用 `p.layer`、`p.dot`、`p.stamp`、`p.line`、`p.rows` 和 `p.box` 在目标像素格绘制。`space=origin` 采用相对原点的左向造型，俯视小格可用 `mirror_grid`。用 `p.right` 另画非对称配件，参考 [工作装](luwen/side.lua) 和 [共用身体的便装](luwen/home.lua)。同一工具支持后续人物的配置、建稿、导出与校验，造型与动作设计仍需逐人绘制。

## 韩启明和魏师傅三人组

在主工程根目录运行。第一条从四份现有源稿重导，最后两条更新并检查[可逐帧播放的动作页](../../docs/chapter-cast/preview.html)。Python 脚本只用标准库。

```powershell
.\assets\aseprite\export-chapter-cast.ps1
python tools/preview_chapter_cast.py --refresh
python tools/preview_chapter_cast.py
```

新增角色时可复用 `diners/rig.lua` 的行走、落座和端碗。人物的 `side.lua` 提供身体比例、手部结构、面部与衣着，`d.cue` 控制专属动作。五拍表情在 `diners/reactions.lua` 读取眼神、口型、点头与侧倾。`config.json` 的 `cues` 逐个登记动作名、毫秒表和支点类型。可选 `pose` 为 `seat`、`stand`、`desk`，对应脚踏 70、地面 79、低办公椅地面 79。临时道具用 `prop_tags` 限定，永久识别点用 `visible_details` 检查。按[四人档案](../../docs/character-art/chapter-cast.md)核对现场接触和剧情触发。

## 东口三人、成年湊、梅姐与邱文海

从已有的六份分层源稿重导，在工程根目录运行以下命令。需要 Aseprite 和 Python 3。第一条同步更新拼图和离线页数据，第二条只校验数据。

```powershell
powershell.exe -NoProfile -ExecutionPolicy Bypass -File assets/aseprite/export-story-cast.ps1
python tools/preview_chapter_cast.py --story
```

需要独立文件时加 `--standalone <新文件路径.html>`。默认导出保留手修。重建单人源稿的 `-RebuildSource` 会覆盖同名文件，先检查本地修改。

- 成人沿用 `diners/rig.lua`、`gesture.lua` 和原有座位检查。`acting.lua` 按同一表情的五拍选择站立、吧台或折凳的手脚位置。给新角色加表情先检查口型、眉眼和动作末帧。
- 儿童的 `diners/children.lua` 使用 36 像素一轮的十二帧步态，人物自带脸型、衣着、身高和道具。新动作写入各自 `config.json` 和 `side.lua` 的顺序表。两个年龄共用脸部辨识点，分别维护身体比例和步幅。
- 通过 `assets/characters/expressions.json` 登记表情和手势，在 `assets/story/story_directions.json` 选择场次。详见[实机验收与示例](../../docs/character-art/story-cast.md)。

## 吧台来访者和非用餐角色

```powershell
powershell.exe -NoProfile -ExecutionPolicy Bypass -File assets/aseprite/export-story-cast.ps1 -Trio
python tools/preview_chapter_cast.py --trio
```

复用上一组脚本。加 `-Trio` 只重导罗骁、纪原、M-08。见[动作、源稿、提示与试演](../../docs/character-art/trio.md)。不加开关仍处理之前六份源稿。

- 用餐角色沿用 `diner`。新体型遮住碗沿时，先核对合成后的远侧袖子。若只需略收远肩，可在角色定义指定 `meal_width`，保留站姿和步态。随身物件应在手指、筷子之后方。
- 等候型来客参考 [M-08](m08/config.json) 的 `visitor`。保留坐凳动作、站坐表情和移动检查，无需捏造用餐或评价。机械头用 `crown_layer` 标记最高层，`eye_check.colors` 只选屏幕眼灯使用的颜色。
- [M-08 的画法](m08/side.lua)通过 `parts`、`leg`、`torso`、`armature`、`head` 定制结构，沿用步幅、肘腕轨迹与脚踏位置。明暗面换向时检查编号和文字的可读性。实际走动要同时看近侧与远侧的接地帧。

## 夜班球迷和老搭档

在工程根目录运行。最后一条可选，指定一个尚未使用的 HTML 文件名即可带走离线版。

```powershell
powershell.exe -NoProfile -ExecutionPolicy Bypass -File assets/aseprite/export-story-cast.ps1 -Night
python tools/preview_chapter_cast.py --night
python tools/preview_chapter_cast.py --night --standalone "$env:TEMP/NightCast.html"
```

- `-Night` 只处理这五位。默认组与 `-Trio` 保持原用途。每个目录的 `config.json`、`side.lua`、`palette.lua` 驱动分层稿与图集。先备份手改过的分层稿，再重导同名角色。
- [邻桌共用动作](diners/night.lua)负责筷尖、握具和看向老四。第一位与第二位使用不同速度、朝向和表情。[老搭档的配置](wei_partner/config.json)把首个空手帧写入 `release`，从零计数。改时长或增删帧时，同时核对桌上的勺子。
- 实机录制、主线分支和用餐复测见[本批档案](../../docs/character-art/night-cast.md)。单人导出会更新图集、帧表和预览。多人实录来自 Godot，改过动作后另录一次。

## 主线角色短表

先用 `python tools/character_brief.py 角色名` 取出场与验收入口。按[速查](../../docs/character-art/start.md)定位需要的图层和动作。下列示例从提饭人提取配置，输出文件和目录都需尚未存在。支持这一组侧视成年人物的五拍表情格式。旧版特殊骨架继续走各自生成器。

```powershell
python assets/aseprite/actor_card.py --sample meal_runner --out "$env:TEMP/actor.json"
# 写新角色时先修改临时短表中的 id、颜色、动作、表情和时间。
python assets/aseprite/actor_card.py --build "$env:TEMP/actor.json" --out "$env:TEMP/new-actor"
python assets/aseprite/actor_card.py --check open_collar meal_runner guarantee_chief frozen_vendor last_rider
```

1. `palette` 六行依次为外套、头发、肤色、裤鞋、辅色、饰物。选 `visitor` 或 `diner`，后者带用餐。可选 `front` 分离桌前像素。按体型调整时长和 `visible_details`，用 `prop_tags` 约束道具只在哪些动作出现。
2. `speaker` 与 `listener` 每行填一个标签、事件名、五拍表情。每拍写眼形、口型，可再写点头、前倾与抬手像素。看[五官](diners/features.lua)和[姿势](diners/acting.lua)。`gestures` 每行填事件名、支撑姿势、逐帧毫秒和可选交接帧 `release`，从 0 起。
3. 取新目录中的 `config.json`、`palette.lua`、`emotions.lua` 放入新角色目录。把 `labels.json` 中单一身份的字段并入 `assets/characters/expressions.json`。独立编写 `side.lua` 的头身、服装、习惯动作及道具。设置 `d.emotions=dofile("新ID/emotions.lua")`，最后 `return dofile("diners/acting.lua")(d)`。短表省去站坐重复配置，不生成同一张脸。
4. 仅新建或确需重建源稿时用 `-RebuildSource`。短表不会改动正式文件。手修以后用普通导出。新增批次沿用 [actor_checks.gd](../../tests/actor_checks.gd)，更新预览名单、场次和接触点。

## 验件、收条与价目表

```powershell
powershell.exe -NoProfile -ExecutionPolicy Bypass -File assets/aseprite/export-story-cast.ps1 -Ledger
python assets/aseprite/actor_card.py --check reader_clerk bookkeeper claimant advance_guest courier
python tools/preview_chapter_cast.py --ledger --standalone "$env:TEMP/ledger-preview.html"
```

[五人档案](../../docs/character-art/ledger-cast.md)含源稿、实录和测试。五人的站坐表情都用短表生成。`diners/ledger.lua` 可按每行左右边界分别画下颌，再由各角色决定头发、眉眼和动作。按新身份取样时可挑 `claimant` 学双手持物，或挑 `advance_guest` 学手、笔尖和痕迹的逐帧接触。普通重导保留手修。单文件试演页需使用尚未占用的文件名。

## 从六个角到末班车

```powershell
powershell.exe -NoProfile -ExecutionPolicy Bypass -File assets/aseprite/export-story-cast.ps1 -Supper
python tools/preview_chapter_cast.py --supper --standalone "$env:TEMP/supper-preview.html"
```

[实机采集](../../docs/character-art/supper-cast.md)结束后，可在运行单文件导出之前用 `python tools/preview_chapter_cast.py --supper --record 逐帧目录`。FFmpeg 只处理预览页登记的实录，检查每段从第 0 帧起连续，全部成功后才写入 GIF。使用 30 Hz 的输入，动图为 15 帧每秒，保持原速。单文件导出使用新文件名。
