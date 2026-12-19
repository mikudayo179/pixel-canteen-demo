# 林澄 · 地下义体诊所的医生

《层间食堂》角色卡 V1 · 2026-12-19 · 基线 `02e9bc0` · [制作档案](README.md) · [首夜人物](../CHARACTERS.md) · [错误案例](cases.md)

| 原尺寸 | 4 倍站姿 | 提箱走向中间座位 |
|---|---|---|
| ![原尺寸](../lin/side-1.png) | ![右手持箱，左手止血贴](../lin/side-4.png) | ![提箱向右](../lin/side-loaded_right.gif) |

![Godot 首夜实录，提箱走到中间凳子，轻推箱子后落座](../lin/scenes/seat.gif)

## 角色卡与取舍

**作者提供的设定。** 林澄，约 33 岁的东亚女性，在下层城区经营地下义体诊所。身材偏瘦，身体健康。常工作到深夜，注意力很集中，说话直接。她记得陶叔的手腕不能再扛重物。职业、气质和服装依据本轮文字角色卡，行为顺序核对[周二剧本](../../restaurant/tuesday.json)。本轮没有林澄的独立参考图。头像、身材比例和朝向参照陆闻修订版在同一场景的显示密度。

**本版画面选择，待作者看图。** 黑发松松挽在颈后，用几缕散发打破轮廓。眉眼收窄，眼下留一层暖灰阴影。卷起的袖口和磨旧的衣摆保留深浅差。用笔、左腰工具包和一盏绿灯说明工作环境。左手背贴白色止血贴，右手提旧式冷运箱。人物转向后这些特征仍归同一侧。保留深灰工作服、长裤和工作鞋。未采用护士裙、武器、装甲或装饰性义体。

- 站姿可见高度 79 像素，发顶到下巴约 19 像素，约 4.16 头身。用[色板](../../tools/aseprite/lin/palette.lua)中的墨色 `#141421`、旧白 `#E4DFCE`、衣褶灰绿 `#9DA9A9`、深灰 `#333646` 和箱灯绿 `#64F597` 区分材质。
- 稳定 ID 为 `lin`。首夜键 `violet` 只标记当晚的席位。角色绘制依据 `profile.id`。未把旧原型 `npc_doctor`、同名人物、其他营业日的同席顾客或相同外观模板当作林澄。街区目前只有赴约入口，没有新增街区精灵、诊所内景或看诊动作。
- 周二有明确提箱文本。周三赴约没有携箱提示，本版空手到店。回看使用同一赴约场景。终端复用空手站姿的头肩。会面内容和芯片来历仍按原剧本，未增写对白或任务。
- 旁白 341 描写推箱时，原工程把人留在门口 x=56。实际走向凳子发生在 345。本版到达 x=192 后才弯身放箱、用脚推近凳子并收腿。这样不会让箱子瞬移到桌下。保留原有走位、到达信号和阅读节奏。

## 接入位置

| 场景与绘制入口 | 稳定身份与位置 | 遮挡和支点 |
|---|---|---|
| [首夜](../../counter/saeki.gd)继承 [house](../../counter/house.gd)、[chapter_room](../../counter/chapter_room.gd) 和 [room](../../counter/room.gd) | 首夜人物表将 `violet` 映射为 `lin`。Stage/Diners 在吧台前，3 倍，入场 (28,86)，中间凳子 (192,88) | 原点在发顶附近。地面 y=79，椅面 y=51，脚踏 y=70，均相对原点。坐下后箱子在画面左侧 x=−22。原固定箱体已移除 |
| [赴约与回看](../../counter/appointment.gd) | 用任务 `quest.contact` 确认身份。Stage/Lin 从 (30,85) 走到 (165,88)，3 倍 | 仍用原来的 `seated` 信号确认到达，`standing` 保持为真。回忆不触发现场口型 |
| [终端](../../home/device.gd) | 用[联系人目录](../../restaurant/saeki.json)同时核对联系人 ID 和说话人。头像位置 (31,0) | 2 倍，裁切为 52×52，后方给发髻留出 5 像素。联系人和对话记录共用 |

[人物入口](../../counter/person.gd)选择身体，保留原提示、食物、蒸汽和高亮。[林澄显示层](../../counter/lin.gd)把事件交给[共用帧序列](../../restaurant/pixel_track.gd)。[台面道具](../../counter/props.gd)负责放下后的芯片。显示层只读事件，不负责结账、发货、写存档或推进时间。

## 动作与证据

下表均已制作和接入。周二的 19 个标签由专项测试记录到实际播放，周三的 2 个标签另查迎接、续玩和回看。每个标签的逐帧毫秒数以[运行映射](../../restaurant/lin.json)为准。

| 触发 | 标签与帧数 | 播放和退出 | 实机证据 |
|---|---|---|---|
| 334 进门，345 走到凳前 | `loaded_right` 16、`idle_right` 3 | 85 像素/秒，56 像素一个双步，移动驱动。站在门口时转待机 | [进门](../lin/scenes/arrival.png) · [走到座位](../lin/scenes/seat.gif) |
| 342、344 站着问话 | `talk_right` 3 | 说话循环，下一行或移动结束口型 | [首夜源稿](../../tools/aseprite/lin/side.aseprite) |
| 抵达中间座位 | `sit_right` 9、`wait_right` 3 | 单次落座，再按当前对白或空闲循环。鞋底从地面移到脚踏 | [落座实录](../lin/scenes/seat.gif) · [坐姿](../lin/scenes/seated.png) |
| 347、351 等对白 | `speak_right` 3、`listen_right` 3 | 根据发言人与视线切换，结束后按餐碗和剧情状态恢复 | [提醒陶叔](../lin/scenes/talk.png) |
| 359 交付成功，366 推碗，398 继续吃面 | `eat_right` 10、`bowl_right` 5 | 陆闻松手后显示一碗。3.7 秒一个取食周期，前 1.15 秒举筷。推碗单次，399 撤碗 | [取食实录](../lin/scenes/eat.gif) · [筷尖](../lin/scenes/bite.png) · [推碗](../lin/scenes/bowl.png) |
| 361、363 说咸与正好 | `taste_right` 5 | 单次低头、抬眼，长对白回到说话。评价取自剧情 | [尝味](../lin/scenes/taste.png) |
| 373 取芯片，375 放下，391 推回 | `pocket_right` 5、`place_right` 6、`push_right` 7 | 分别单次。取出后保持，放下第 4 帧交给台面，推回时台面横坐标从 210 移至 222 | [取](../lin/scenes/pocket.png) · [放](../lin/scenes/place.png) · [推](../lin/scenes/push.png) |
| 留意台面、陆闻敲台及收手 | `glance_right` 3 | 对应旁白期间低头循环，下一句重选 | [视线](../lin/scenes/watch.png) |
| 400 付款，406 提箱，407 最后一句 | `pay_right` 6、`rise_right` 9、`farewell_left` 3 | 付款和起身各一次，转身说话循环，离开时中断 | [付款](../lin/scenes/pay.png) · [提箱实录](../lin/scenes/rise.gif) · [门前一句](../lin/scenes/farewell.png) |
| 408 走到门边，410 离开 | `leave_left` 16、`idle_left` 3 | 门边停下保持左向，继续移动后由原到达信号移除 | [离场实录](../lin/scenes/exit.gif) · [空席与芯片](../lin/scenes/exit.png) |
| 周三赴约、标题回看、终端头像 | `walk_right` 16、`visit_right` 3 | 空手走到 165 后站立等候，头像只用待机，随面板退出 | [赴约](../lin/scenes/lin-walk.png) · [等待](../lin/scenes/lin-arrival.png) · [C 线续玩](../lin/scenes/lin-warning.png) · [中文终端](../lin/scenes/device.png) · [英文终端](../lin/scenes/device-en.png) |

## 源稿与重导

[分层源稿](../../tools/aseprite/lin/side.aseprite) · [透明图集](../../assets/characters/lin/side.png) · [帧矩形与时长](../../tools/aseprite/lin/side.json) · [配置](../../tools/aseprite/lin/config.json) · [绘制模块](../../tools/aseprite/lin/side.lua) · [工具说明](../../tools/aseprite/README.md)

画布 80×88，原点 (40,4)，地面 (40,83)，椅面 (40,55)。右手提柄点进场 (−13,48)，离场 (−9,48)，相对原点。14 层、137 帧、21 个标签。图集 960×1056，每行 12 格，最后 7 格透明，运行映射不索引空格。最近邻显示，无损导入，关闭 mipmaps。

工程根目录下的普通重导命令会保留手修源稿。只有确定要从绘制代码覆盖源稿时才使用 `-RebuildSource`。

```powershell
.\tools\aseprite\export.ps1 -Character lin
```

## 验收与后续

- Aseprite 1.3.18.7 CLI 重新打开源稿，逐帧核对透明边界、时长、格序、同标签重复、脚底、脚踏、掌心与提手。8 个原地 GIF 帧数匹配。原尺寸与 4 倍像素一致。18 份林澄相关文件重导前后 SHA-256 一致。陆闻在副本重导，41 份对照文件无差异。
- Godot 4.8 隔离工程与独立用户目录。无界面 A、B 英文、C 分别通过 155、153、154 项。图形版林澄专项走完整 A 线，无界面及图形各通过 207 项，包含 19 个首夜标签和赴约检查。图形版 B、C 分别通过 153、154 项。均核查通过标记及日志。原速实录来自 30 帧/秒连续画面，落座 82 张、用餐 110 张、起身 27 张、离场 71 张。
- 检查 30、60、120 帧/秒的位移步态，快速过对白、暂停、[放芯片后续玩](../lin/scenes/continue-375.png)、[付款后续玩](../lin/scenes/continue-400.png)、[周三常客](../lin/scenes/orders2.png)、[周五换人](../lin/scenes/friday.png)。复用原存档时恢复结果，动作不重复执行交易。负向测试在未保存的副本中错移手掌、箱体和支撑腿，校验分别拒绝。
- 回归通过陆闻 73 项、旧章五路线 64 / 61 / 62 / 63 / 71、旧吧台 62、餐馆 142、指针 81、首班两种节奏及旧章和旧吧台跨进程续玩。两个旧场景各启动 240 帧，仅验证入口。
- 本次使用模拟输入和实机画面抽查。未做发行包构建或全程人工试玩。**待作者评价**低发髻与倦容、提箱姿势、推箱时间和周三空手的选择。后续修改保留人物左右和稳定身份，按[案例 05、06](cases.md)复查边界与遮挡。

按[测试说明](../TESTING.md)准备含当前文件的隔离副本并定义 `Invoke-BarStoryTest` 后执行。图形录制用独立空目录，`--steps` 可省略。

```powershell
Invoke-BarStoryTest lin lin
New-Item -ItemType Directory -Path "$qa\shots-lin","$qa\steps-lin" -Force | Out-Null
& $g --path "$qa\project" --resolution 1152x648 --audio-driver Dummy --disable-vsync --fixed-fps 30 --quit-after 30000 res://tests/lin.tscn -- "--capture=$qa\shots-lin" "--steps=$qa\steps-lin" 2>&1 | Tee-Object "$qa\lin-gui.log"
```

[专项测试](../../tests/lin.gd)继承[整条路线测试](../../tests/saeki.gd)。检查日志里的 `LIN_PASS` 和最终的 `SAEKI_PASS` 两个标记。
