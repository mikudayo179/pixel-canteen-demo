# 林澄 · 地下义体诊所的医生

《层间食堂》角色卡 V2 · 2026-12-19 · 基线 `a67785e` · [制作档案](README.md) · [首夜人物](../CHARACTERS.md) · [错误案例](cases.md)

| 原尺寸 | 4 倍站姿 | 空手走向中间座位 |
|---|---|---|
| ![原尺寸](../lin/side-1.png) | ![空手站姿，左手止血贴](../lin/side-4.png) | ![空手向右](../lin/side-walk_right.gif) |

## 2026-12-20　表情随对白复用

**作者反馈。** 作者确认 V2 的落座问题已解决，认可修订后的表情。剧本仍在创作中，希望后续能方便地给新台词安排这些反应。保留 `701439e` 的图集、原速和全部分层源稿。

**写稿。** [离线试演](expressions.html)支持 7 种开口表情、3 种无声反应和普通说话。写正常对白即可，也可以写“林澄【挑眉】你扛了。”。接入时按[写稿与复用说明](expressions.md)将提示和正文分开。下面的事件号用于定位 V2 原场景。

**工程。** 在原有事件上补了 17 处表情、8 处手势。首夜读取角色 ID 和事件上的标记。旧档续玩按已选分支还原箱子、碗和起身状态。没有新增事件，去掉两个提示字段后，周二全部 353 个事件与 `701439e` 相同。没有改中英文正文、分支、存档格式或其他人的表演。

**本轮验证。** Godot 4.8 隔离专项通过 26 项，林澄整条 A 线通过 279 项。11 段实机连续画面共 784 张，与 V2 对应 PNG 逐个比对一致。用 V2 原工程在隔离目录生成 12 个首夜存档，在新版逐个续玩，核对位置、姿态、钱款、时间、付款记录与库存。另在临时副本调换两句、插入对白与旁白、复用编号并跳过未选分支，中英文各验 9 处表演以及改稿后的续玩。测试稿未进入正式剧情。三条主线路线、陆闻、旧章五路线、经营及跨进程续玩回归通过。

## 2026-12-19　V2 落座、表情和提箱修订

作者反馈初版落座有顿挫，不同台词的表情太像。冷运箱按作者选择只在首夜进出门时短暂出现，保留原中英文剧本。其余人物、造型主色、剧情、交易与存档格式保持原样。

![同一段实机走位，左边是初版，右边是修订](../lin/scenes/seat-review.gif)

**落座。** 初版 `a67785e` 的 9 帧同时承担放箱、落座和收脚。V2 从走路最后一步接入，手先扶凳，屈膝时身体略向前，重心落到座面后再先后收脚。落座 22 帧共 910 毫秒，起身 15 帧共 640 毫秒。两段分别设计。对比图按相同游戏时间并排，结尾多停约 0.37 秒便于观察。[完整落座](../lin/scenes/seat.gif) · [起身转向](../lin/scenes/rise.gif)

**表情。** 先看陶叔手腕，再抬眼提醒他。被否认时略挑眉。尝汤时眯眼抿嘴，解释“正好”时松开眉头，嘴角微抬。试探陆闻时身体前倾，强调“别联网”时手抬到半空就收回。关键句说完停在收口表情。[静态对照](../lin/scenes/expressions.png)

![从 6 段实机录制中截取的对白反应，短片段在末帧停留](../lin/scenes/expressions.gif)

**下次复用。** 同座高优先试用[关节关键帧](../../assets/aseprite/stool.lua)，按步态、身高、衣摆和扶凳习惯调姿势。查看[双脚交接检查](../../assets/aseprite/check_stool.lua)、[复用说明](../../assets/aseprite/README.md#落座与起身复用)和[第 07～09 项案例](cases.md)。保留旧版提交作为反测样本。

## 角色卡与取舍

**作者提供的设定。** 林澄，约 33 岁的东亚女性，在下层城区经营地下义体诊所。身材偏瘦，身体健康。常工作到深夜，注意力很集中，说话直接。她记得陶叔的手腕不能再扛重物。职业、气质和服装依据本轮文字角色卡，行为顺序核对[周二剧本](../../assets/story/tuesday.json)。本轮没有林澄的独立参考图。头像、身材比例和朝向参照陆闻修订版在同一场景的显示密度。

**本版画面选择，待作者看图。** 黑发松松挽在颈后，用几缕散发打破轮廓。眉眼收窄，眼下留一层暖灰阴影。卷起的袖口和磨旧的衣摆保留深浅差。用笔和左腰工具包说明工作环境。左手背贴白色止血贴，进出门时右手提旧式冷运箱，箱上一点绿光表示设备仍在运行。人物转向后这些特征仍归同一侧。保留深灰工作服、长裤和工作鞋。未采用护士裙、武器、装甲或装饰性义体。

- 站姿可见高度 79 像素，发顶到下巴约 19 像素，约 4.16 头身。用[色板](../../assets/aseprite/lin/palette.lua)中的墨色 `#141421`、旧白 `#E4DFCE`、衣褶灰绿 `#9DA9A9`、深灰 `#333646` 和箱灯绿 `#64F597` 区分材质。
- 稳定 ID 为 `lin`。首夜键 `violet` 只标记当晚的席位。角色绘制依据 `profile.id`。未把旧原型 `npc_doctor`、同名人物、其他营业日的同席顾客或相同外观模板当作林澄。街区目前只有赴约入口，没有新增街区精灵、诊所内景或看诊动作。
- 周二有明确提箱文本。周三赴约没有携箱提示，本版空手到店。回看使用同一赴约场景。终端复用空手站姿的头肩。会面内容和芯片来历仍按原剧本，未增写对白或任务。
- **收箱和取箱的时机。** 341 在门边 x=56，林澄把箱子轻推至吧台端部遮挡处。345 空手走到中间座位 x=192。原文 406 写“她提起冷运箱。”，此时角色还在凳前。画面先起身，407 转身说话，408 到达门边 x=55 后才取箱。409 门铃响起时仍手持，410 离开。这样保留了原文、走位和到达信号。快速翻页会缩短可见动作。

## 接入位置

| 场景与绘制入口 | 稳定身份与位置 | 遮挡和支点 |
|---|---|---|
| [首夜](../../counter/saeki.gd)继承 [house](../../counter/house.gd)、[chapter_room](../../counter/chapter_room.gd) 和 [room](../../counter/room.gd) | 首夜人物表将 `violet` 映射为 `lin`。Stage/Diners 在吧台前，3 倍，入场 (28,86)，中间凳子 (192,88) | 原点在发顶附近。地面 y=79，椅面 y=51，脚踏 y=70，均相对原点。门边处理箱子。走向座位、落座、用餐、起身和走回门口全程空手 |
| [赴约与回看](../../counter/appointment.gd) | 用任务 `quest.contact` 确认身份。Stage/Lin 从 (30,85) 走到 (165,88)，3 倍 | 仍用原来的 `seated` 信号确认到达，`standing` 保持为真。回忆不触发现场口型 |
| [终端](../../home/device.gd) | 用[联系人目录](../../assets/story/saeki.json)同时核对联系人 ID 和说话人。头像位置 (31,0) | 2 倍，裁切为 52×52，后方给发髻留出 5 像素。联系人和对话记录共用 |

[人物入口](../../counter/person.gd)选择身体，保留原提示、食物、蒸汽和高亮。[林澄显示层](../../counter/lin.gd)把事件交给[共用帧序列](../../restaurant/pixel_track.gd)。[台面道具](../../assets/maps/diner/props.gd)负责放下后的芯片。显示层只读事件，不负责结账、发货、写存档或推进时间。

## 动作与证据

下表的动作均已制作、接入并经 Godot 实机验证。首夜专项观察到 32 个标签。周三复用空手步态，另查赴约待机、续玩、终端和回看。逐帧毫秒数见[运行映射](../../assets/characters/lin/atlas.json)。

| 场景与触发 | 标签与帧数 | 播放和退出 | 实机证据 |
|---|---|---|---|
| 334 进门至 339 | `loaded_right` 16、`carry_right` 3 | 右手提箱，速度 85 像素/秒，双步 56 像素。停在门边等候 | [进门](../lin/scenes/arrival.png) · [进门与收箱](../lin/scenes/enter.gif) |
| 341 收箱，342、344 问话 | `stow_right` 21、`idle_right` 3、`talk_right` 4 | 放下、脚尖轻推后进入空手站姿，说话或走动切换 | [收箱](../lin/scenes/stow.png) · [点餐](../lin/scenes/ask.png) |
| 345 走到凳前落座 | `walk_right` 16、`sit_right` 22、`wait_right` 4 | 位移驱动步态，抵达后落座一次，坐稳再按当前对白或待机播放 | [全程](../lin/scenes/seat.gif) · [扶凳](../lin/scenes/lower.png) · [坐稳](../lin/scenes/seated.png) |
| 347 问候老板，351 提醒陶叔，353 简短回应 | `greet_right` 4、`care_right` 7、`dry_right` 5 | 身体朝右，先转头向左问候，再看右侧陶叔。停在尾帧直到下一句。365、396 复用挑眉 | [老板](../lin/scenes/n347.png) · [留意手腕](../lin/scenes/talk.png) · [你扛了](../lin/scenes/dry.png) |
| 350、352 等听人说话，368 询问终端 | `listen_right` 4、`speak_right` 5 | 普通对话按发言人与视线切换，结束后按餐碗和剧情状态恢复 | [分层源稿](../../assets/aseprite/lin/side.aseprite) · [路线断言](../../tests/lin.gd) |
| 359 交付成功，366 推碗，398 继续吃面 | `eat_right` 10、`bowl_right` 5 | 陆闻松手后显示一碗。3.7 秒一个取食周期，前 1.15 秒举筷。推碗单次，399 撤碗 | [取食](../lin/scenes/eat.gif) · [筷尖](../lin/scenes/bite.png) · [推碗](../lin/scenes/bowl.png) |
| 361 “咸。”，363 “正好。” | `taste_right` 5、`ease_right` 8 | 前一句面对碗，后一句抬眼回应。各演一次，停在尾帧，翻页退出 | [咸](../lin/scenes/taste.png) · [正好](../lin/scenes/ease.png) |
| 371、381 追问，392 叮嘱 | `probe_right` 7、`warn_right` 7 | 提问时抬眉前倾，叮嘱时收紧眉眼，下一句重选 | [追问](../lin/scenes/probe.png) · [别联网](../lin/scenes/warn.png) |
| 373 取芯片，375 放下，391 推回 | `pocket_right` 5、`place_right` 6、`push_right` 7 | 分别单次。取出后保持，放下第 4 帧交给台面，推回时台面横坐标从 210 移至 222 | [取](../lin/scenes/pocket.png) · [放](../lin/scenes/place.png) · [推](../lin/scenes/push.png) |
| 留意台面，380 看陆闻，383、385 留意敲台及收手 | `glance_right` 3、`watch_right` 4 | 分别看芯片与追踪对方的手，旁白结束后重选 | [台面](../lin/scenes/continue-375.png) · [视线](../lin/scenes/watch.png) |
| 400 付款，406 起身，407 最后一句 | `pay_right` 6、`rise_right` 15、`idle_left` 3、`farewell_left` 4 | 付款和起身各一次，转向门口说话，离开时中断 | [付款](../lin/scenes/pay.png) · [起身](../lin/scenes/rise.gif) · [最后一句](../lin/scenes/farewell.png) |
| 408 走回门边取箱，409 门铃，410 离开 | `walk_left` 16、`fetch_left` 19、`carry_left` 3、`leave_left` 16 | 空手走到门边再取，停下时提箱朝左，继续移动后由原到达信号移除 | [取箱](../lin/scenes/fetch.png) · [提住](../lin/scenes/doorway.png) · [离开](../lin/scenes/exit.gif) · [空席与芯片](../lin/scenes/exit.png) |
| 周三赴约、标题回看、终端头像 | `walk_right` 16、`visit_right` 3 | 空手走到 165 后站立等候，头像只用待机，随面板退出 | [赴约](../lin/scenes/lin-walk.png) · [等待](../lin/scenes/lin-arrival.png) · [C 线续玩](../lin/scenes/lin-warning.png) · [中文终端](../lin/scenes/device.png) · [英文终端](../lin/scenes/device-en.png) |

## 源稿与重导

[分层源稿](../../assets/aseprite/lin/side.aseprite) · [透明图集](../../assets/characters/lin/side.png) · [帧矩形与时长](../../assets/aseprite/lin/side.json) · [配置](../../assets/aseprite/lin/config.json) · [绘制模块](../../assets/aseprite/lin/side.lua) · [工具说明](../../assets/aseprite/README.md)

画布 80×88，原点 (40,4)，地面 (40,83)，椅面 (40,55)。右手提柄点进场 (−13,48)，离场 (−9,48)，相对原点。15 层、266 帧、33 个标签。表情独立在 `Expression` 层。`Cooler` 仅在配置列出的 6 个门口动作中出现。图集 960×2024，每行 12 格，最后 10 格透明，运行映射不索引空格。最近邻显示，无损导入，关闭 mipmaps。

工程根目录下的普通重导命令会保留手修源稿。只有确定要从绘制代码覆盖源稿时才使用 `-RebuildSource`。

```powershell
.\assets\aseprite\export.ps1 -Character lin
```

## 验收与后续

- Aseprite 1.3.18.7 CLI 重新打开源稿，逐帧核对透明边界、时长、格序、同标签重复、脚底、脚踏、掌心与提手。9 个原地 GIF 帧数与时长匹配。原尺寸与 4 倍像素一致。19 份林澄相关文件重导前后 SHA-256 一致。副本里从 Lua 重建林澄后比对 18 份文件，重导陆闻后比对 38 份文件，均排除可编辑源稿，比对无差异。
- Godot 4.8 隔离工程与独立用户目录。无界面 A、B 英文、C 分别通过 155、153、154 项。图形版林澄专项走完整 A 线，无界面及图形各通过 253 项，包含 32 个首夜标签和赴约检查。图形版 B、C 分别通过 153、154 项。均核查通过标记及日志。原速实录来自 30 帧/秒连续画面，进门 55 张、走到凳前并落座 82 张、用餐 110 张、起身 27 张、离场 99 张。另采集 6 段表情。
- 检查 30、60、120 帧/秒的位移步态和 22 帧落座连续性，快速过对白、暂停、[放芯片后续玩](../lin/scenes/continue-375.png)、[付款后续玩](../lin/scenes/continue-400.png)、[周三常客](../lin/scenes/orders2.png)、[周五换人](../lin/scenes/friday.png)。复用原存档时恢复结果，动作不重复执行交易。另模拟 334、341、345、406、408、409 的恢复状态。旧稿在第 2 帧被拒绝。副本里刻意移动头发、鞋底、交接支撑脚和末帧手掌，校验均拒绝。
- 回归通过陆闻 73 项、旧章五路线 64 / 61 / 62 / 63 / 71、旧吧台 62、餐馆 142、指针 81、首班两种节奏及旧章和旧吧台跨进程续玩。两个旧场景各启动 240 帧，仅验证入口。
- 本次使用模拟输入和实机画面抽查。未做发行包构建或全程人工试玩。落座和表情已获作者认可。门口取箱与旁白的时间差仍待评价。后续按[案例 05～10](cases.md)复查。

副本中选取同一表情的两个不同位置作[代表帧](../../assets/aseprite/README.md#比较对白表情)，再将提箱入场动作从道具允许列表中移除。两次错误配置均被拒绝，恢复配置后通过。

按[测试说明](../TESTING.md)准备含当前文件的隔离副本并定义 `Invoke-BarStoryTest` 后执行。图形录制用独立空目录，`--steps` 可省略。

```powershell
Invoke-BarStoryTest lin lin
New-Item -ItemType Directory -Path "$qa\shots-lin","$qa\steps-lin" -Force | Out-Null
& $g --path "$qa\project" --resolution 1152x648 --audio-driver Dummy --disable-vsync --fixed-fps 30 --quit-after 30000 res://tests/lin.tscn -- "--capture=$qa\shots-lin" "--steps=$qa\steps-lin" 2>&1 | Tee-Object "$qa\lin-gui.log"
```

[专项测试](../../tests/lin.gd)继承[整条路线测试](../../tests/saeki.gd)。检查日志里的 `LIN_PASS` 和最终的 `SAEKI_PASS` 两个标记。
