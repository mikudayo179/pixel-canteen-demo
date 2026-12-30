# 日常营业的五位食客

2026.12.30 收官整合保留进出通道和业务时点。靠凳收步、起身提盒、邻座说话时吃完一口、陶叔加料与未加料两种反应见 counter/diner.gd、luwen.gd 和 tao.gd。送达后等交接帧松手再走向下一口锅。回看洒水一幕保留盘沿，不重复泼水。用 tests/diners、dining、service_story 复核，后者另测连续点锅、到桌前改看另一人、暂停及存退。原速观感和高凳一场的站姿仍待作者判断。

[进出、落座与起身实机对照](../dining/motion/README.md)

[人物索引](README.md) · [动作合看](../diners/service.gif) · [用餐纠错](cases.md) · [隔离测试](../TESTING.md)

五人按绿夹克、红围巾、灰衬衫、蓝外套、棕帽子排列。第一排站立，第二排与凳子一起看，第三排只留灰度上半身。凳子和底色只出现在对照图里。

![同尺度站姿、坐姿和遮挡辨认](../diners/lineup.png)

## 把谁放到哪个座位

只在 [daily.tscn](../../counter/daily.tscn) 的日常营业中使用。由 [saeki.json](../../assets/story/saeki.json) 的 `guests` 和 `rosters` 决定顾客身份。美术卡中的职业联想只用于造型。没有增加剧情、经营规则、奖励或存档字段。

| 人物与分层源稿 | 识别和节奏 | 帧数 / 标签数 | 映射、图集和实机用餐 |
|---|---|---|---|
| [绿夹克](../../assets/aseprite/guest_green/side.aseprite) | 方下巴、短寸、宽肩补片、识别扣。重心靠前，夹菜快，提早放低筷子 | 119 / 12 | [guest_green](../../assets/characters/guest_green/atlas.json) · [PNG](../../assets/characters/guest_green/side.png) · [实机](../diners/scenes/guest_green-meal.png) |
| [红围巾](../../assets/aseprite/guest_red/side.aseprite) | 高马尾、单侧围巾结、旧通行夹。进食稍快，等待时回头看门 | 126 / 13 | [guest_red](../../assets/characters/guest_red/atlas.json) · [PNG](../../assets/characters/guest_red/side.png) · [实机](../diners/scenes/guest_red-meal.png) |
| [灰衬衫](../../assets/aseprite/guest_grey/side.aseprite) | 齐耳直发、窄框镜腿模块、溜肩。坐稳后放松，聊天时轻点头，小口慢吃 | 119 / 12 | [guest_grey](../../assets/characters/guest_grey/atlas.json) · [PNG](../../assets/characters/guest_grey/side.png) · [实机](../diners/scenes/guest_grey-meal.png) |
| [蓝外套](../../assets/aseprite/regular_blue/side.aseprite) | 灰鬓、高领内衬、温控扣，双手拢在身前。只对实际汤品暖手、低头喝汤 | 137 / 13 | [regular_blue](../../assets/characters/regular_blue/atlas.json) · [PNG](../../assets/characters/regular_blue/side.png) · [实机](../diners/scenes/regular_blue-meal.png) |
| [棕帽子](../../assets/aseprite/regular_brown/side.aseprite) | 低帽檐、磨白布标、短卷发和帆布背心。落座后扶一次帽檐，再看灶台 | 130 / 13 | [regular_brown](../../assets/characters/regular_brown/atlas.json) · [PNG](../../assets/characters/regular_brown/side.png) · [实机](../diners/scenes/regular_brown-meal.png) |

座位表按进店顺序从右向左读。`tests/diners.tscn` 在独立测试档设置日期、库存和菜单，加载实际营业场景，让现有控制器完成进店、聊天、烹饪、交付、评分和离店。四套组合通过测试直接进入，各轮均验证三次正常付款。图中日期不代表从头自然游玩到当天。

| 实机 | mint，x=250 | amber，x=192 | violet，x=134 |
|---|---|---|---|
| [第 2 天](../diners/scenes/roster0.png) | 绿夹克 | 红围巾 | 蓝外套 |
| [第 3 天](../diners/scenes/roster1.png) | 棕帽子 | 蓝外套 | 灰衬衫 |
| [第 4 天](../diners/scenes/roster2.png) | 灰衬衫 | 绿夹克 | 棕帽子 |
| [第 5 天](../diners/scenes/roster3.png) | 蓝外套 | 红围巾 | 棕帽子 |

## 动作怎样进入和退出

[Person](../../counter/person.gd) 按 `guest` 和 `data.id` 选图，未登记的人沿用原画法。[日常场景](../../counter/daily.gd) 提供状态、剩余时间和对话框。[食客显示](../../counter/diner.gd) 复用 `PixelTrack`，不接管订单或离场信号。帧格 80×92，原点 (40,6)，鞋底 (40,85)，座面 (40,57)，脚踏相对原点 y=70。站姿的 `idle_right` 有 3 帧，供预览和站立回退，正常进门直接走。

| 触发 | 标签与帧数 | 退出和复查 |
|---|---|---|
| `_enter_guest`、`_seat` | `walk_right` 16 → `sit_right` 22 | 85 像素/秒，步幅 58。按位移推进，原有 `seated` 照常发出，动画接最后支撑脚，再错开收脚。[落座](../guest_green/side-sit_right.gif) |
| 落座、等餐 | `wait_right` 6，棕帽子 `brim_right` 11，红围巾 `glance_right` 7 | [扶帽](../regular_brown/side-brim_right.gif) 只从落座尾帧进入。等餐偶尔[回望](../guest_red/side-glance_right.gif)，对话、交餐或离开可打断 |
| 交谈和旁听 | `speak_right` 6，`listen_right`、`watch_right` 各 4 | 说话者有口型，旁听者按场景视线转头。字幕结束回等餐。[现场](../diners/scenes/guest_grey-talk.png) |
| 实际交餐，`eating` | `eat_right` 13，蓝外套汤品 `warm_right` 18 | 从陆闻的 `served` 读取松手帧，现为 305 ms。约 5 秒里留足一整口和收手的时间。餐具对准场景绘制的菜品。[喝汤](../diners/scenes/blue-soup.gif) · [非汤品](../diners/scenes/blue-noodles.png) |
| `rated` | `happy_right` 或 `calm_right` 各 7 | 撤菜后按原评分显示约 2.4 秒。[满意](../diners/scenes/regular_brown-rated.png) · [平静](../diners/scenes/blue-calm.png) |
| `gone` | `rise_right` 15 → `walk_left` 16 | 原场景立即腾座。起身时图像留在凳前，余程按实际画面位移迈步，按原 `reached` 释放。[起身](../diners/scenes/guest_red-rise.png) |
| 暂停、对话、继续 | 从 `runtime.meal` 还原进度 | [汤碗恢复](../diners/scenes/continue-soup.png) · [评价恢复](../diners/scenes/continue-rating.png)。无需增加存档键，扶帽、到店、扣料和收款不重演 |

![营业中五人同步对看](../diners/service.gif)

上图由五次真实出场的镜头拼排。游戏每次最多三人。每秒采集 30 帧，按原速取 15 帧回放，短片段以末帧补齐。为便于比较，长等待缩短，省略做菜和镜头外的路程。单独导出的动作 GIF 不含餐点，合成效果以实机为准。

## 重导与第六人

在开发仓库根目录运行。两条命令分别用于整批和单人，都会保留 Aseprite 手修。

```powershell
powershell.exe -NoProfile -ExecutionPolicy Bypass -File .\assets\aseprite\export-diners.ps1
powershell.exe -NoProfile -ExecutionPolicy Bypass -File .\assets\aseprite\export.ps1 -Character regular_blue
```

1. 先确认新顾客已有业务身份和出场位置。检查 `assets/characters/<id>/atlas.json` 没有同名剧情。顾客轮换、数值和对白由玩法数据负责。
2. 在 `assets/aseprite/<id>/` 增加 `config.json`、`palette.lua` 和 `side.lua`。从 [公共动作](../../assets/aseprite/diners/motion.lua) 继承帧格和节奏，从 [共用绘制](../../assets/aseprite/diners/rig.lua) 继承步态、坐姿和手臂。重画头脸、衣领、肩线和小配件，调整身材、手长、坐姿和停顿。填好 `visible_details`，单独看灰度遮挡图。
3. 新 ID 首次建稿可在确认目录里没有源稿后使用 `export.ps1 -Character 新ID -RebuildSource`。已有母版始终用上方普通重导。提交 `side.aseprite`、`side.json`、PNG、Godot 生成的 `.import`、动作映射和预览。按稳定 ID 在 `counter/diner.gd` 的 `SHEETS` 登记，批量导出和对照图会读取 `guests`。
4. 把新增的真实出场组合加入 [营业测试](../../tests/diners.gd)。特有动作要单独验证进入、打断、退出和读档。新增汤品若不沿用 `_soup` 命名，要同步检查动作选择。改变场景布局时重新量门口、座位和脚踏。

## 验收记录 · 2026-12-21

- Steam Aseprite 1.3.18.7 回读五份分层源稿，631 帧，63 个标签。复核透明边缘、独立图层、眼睛、动作差异、实机锚点、步态、餐具和遮挡。批量重导核对 98 个源文件、图集、帧表、映射、预览和相关文件，内容一致。
- Godot 4.8 隔离副本。中英文各通过 `DINERS_PASS 427`，覆盖四套真实名单的 12 个位置和五人 × 三座 × 30/60/120 Hz 共 45 组移动模拟。测试还覆盖无菜 25 秒离开、超时、再访、蓝外套点葱油拌面，以及对话打断、暂停、读档。低分测试推进一张订单的等待时钟后交由原评分逻辑结算。
- 首夜 A、B 英文、C 路线通过。佐伯修一、陆闻表情、江岚、陶叔专项三路线，林澄和陆闻场景专项通过。五种章节分支、跨进程存读档、指针、首班、`counter_story` 与 `restaurant_smoke`（142 项）通过。`daytime_test` 和 `nighttime_test` 仅作启动检查。
- [主线进餐实录](../diners/scenes/story-meals.gif) 从左到右为林澄、江岚、陶叔尝汤、陶叔端碗。不同动作各自从实机截取，较短者停在末帧。双手喝汤的遮挡见[案例 16](cases.md)。陆闻另见[脸型微调](../LuWen.md)。视觉取舍待作者体验。
