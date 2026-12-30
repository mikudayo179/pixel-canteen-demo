# 《吧台故事》第一章 · 接过钥匙

2026-12-15 · Godot 4.8.stable.steam.6b1d9928d · GDScript · GL Compatibility

## 如何开始

- 用 Godot 4.8 导入根目录 `project.godot`，按 F5 运行 `main_menu.tscn`。独立版先完整解压，再运行同目录有 PCK 的 `BarStory.exe`。Web 版用 HTTP 服务打开 `index.html`，详见[构建说明](Build.md)。
- Windows 左上角可切中文。第一次玩本章请选择 **New game / 开始游戏**。若继续的是旧原型存档，仍会走旧流程。新游戏会询问是否替换已有进度。
- 系统自动保存。餐馆可用「收店 → 保存并返回主菜单」，住所用右上角按钮。电脑版当前存档为 `user://bar_story_ch1.cfg`，Windows 对应 `%APPDATA%\Godot\app_userdata\食堂经营 Demo\bar_story_ch1.cfg`。已有的 `bar_story.cfg` 和 `restaurant_progress.cfg` 保留原文件。新槽为空时可继续旧档，后续写入新槽。浏览器使用当前站点的本地存储。
- 首晚在[店门口](screenshots/ch1-door.png)按 E。按 E、Enter 或点击推进对白，依次查看四处设施，Esc 关闭面板。挂营业牌后，点击右侧戴帽子的拾荒者接单，点炒锅，勾选[大米和鸡蛋](screenshots/ch1-rice.png)再开火。等「取餐」亮起再点炒锅，点顾客并上菜。B 开背包，O 查看订单，空格可把握火候。
- 回家点[旧照片](screenshots/ch1-photo.png)、收音机或电脑，点床睡到早上。点击「前往街区」，用 WASD、方向键或鼠标移动，E 或点击互动。北边是市场，南边进店，M 改菜单，R 查食谱。[街区示意](screenshots/ch1-block.png)。
- 第二晚收店后，回电脑打开「消息 → 旧资料」。屏幕明确提示第一章完成。想继续交付可睡到第三天。

![高管和拾荒者同桌](screenshots/ch1-shared.png)

## 项目审查与改动

开发前版本为 `35d2d05`。原工程已能在街区、横向吧台和住所间切换，已有三席顾客、餐厨系统、街坊带米委托、简单收件箱和存档。开局从街区开始，缺少接店、医生委托和章节结束点。旧顶视经营、原横向场景及历史[验收记录](Bar-Story.md)保留。

| 范围 | 实际变更 |
| --- | --- |
| 入口和进度 | `main_menu.gd`、`game_state.gd`、`restaurant/checkpoint.gd` 接入章节和第 3 版存档。继承旧场景，沿用 GameState 单例。 |
| 新增章节数据 | `assets/story/chapter.json` 放置开局库存、现金、角色 ID、双语对白、同桌条件和报酬。`restaurant/chapter.gd` 管理状态、独立物品、信任和已读标记。 |
| 店门与餐馆 | 新增 `counter/door`、`counter/chapter_room` 场景及脚本。修改 `restaurant/storefront.gd`、`counter/` 下的 room、service、person、countertop、choice、hud 和 `restaurant/kitchen/recipe_panel.gd`。复用票据、库存、原有三厨具、加料、品质和收款逻辑。 |
| 城市与住所 | 新增 `counter/block`、`home/apartment` 场景及脚本和 `assets/maps/district/sites.gd`。调整 `counter/street.gd`、`assets/maps/home/interior.gd`。复用玩家、网格寻路、市场、采集、街坊与床。 |
| 文案、音频与测试 | `assets/story/english.json`、`restaurant/soundscape.gd` 新增英文界面和合成电台曲。新增 `tests/chapter.tscn`、`tests/chapter.gd`。旧 `tests/counter_story.gd` 改为直接进入旧模式，新测试实际点击主菜单。 |

## 完成范围

**P0 已打通。** 第一天从接店开始，三位客人各有座位和订单。拾荒者付款且高管与他都在场才触发一次同桌交流。随后玩家可选择是否询问医生，得到同意后仍能婉拒。第二晚有四席，旧同事的来访与医生线独立。打烊离场后电脑才解锁标题，不展示记录正文。

- `quest_old_power_module` 从未接受进入进行中、已取得、已交付、已完成，或直接拒绝。模块单独保存为 `item_old_power_module`。接受日之后才能搜索，交付只消耗一个模块，医生致谢结束时结算一次。接单日、签收日、已付款标记、信任和对白标记一起存档。
- 日期由睡眠推进。采集消耗有限体力，采购和调查推进时钟。搜索耗时 30 分钟，交付 10 分钟，两者不扣体力。街区南门随时可营业，即使材料不够接满订单也能推进剧情。收店会清掉未上菜的餐点，确认前有提示。
- 只有首晚第一碗饭必须完成。第二晚旧同事在有可用食材时下单，玩家可选择先收店。第二晚的离店提示、回家解锁、查看标题各有独立标记。存档恢复已完成事件。尚在播放的短对话从本段开头恢复，入座中断从入场开始恢复。

**P1 部分完成。** 电脑有消息、[委托与信任](screenshots/ch1-request.png)、新闻、账本和旧资料，收音机可开关。沿用原有 9 种食材、11 个食谱条目、解锁条件、加料标签、偏好和火候。实现了按在场组合和付款触发的同桌事件。没有新增味噌汤、配方发现图鉴、通用多事件排程器或完整人物关系面板。

## 实际验收

自动回放在真实场景中发送鼠标和键盘事件，使用独立测试存档。每条路线的检查数包含相同的开场步骤。[测试输出摘录](Chapter-replay.txt)保留了接受路线和跨进程测试的检查项。

| 验收项 | 操作与实际结果 |
| --- | --- |
| 启动、接店 | 通过。从标题进店，交钥匙，检查四项，手动开门。开场没有身份履历说明。 |
| 经营与同桌 | 通过。三客同屏，选错厨具不能开始。原料各从 4 减到 3，取餐前钱包为 25。标准首单后余额为 41，仅记 1 单，进入五句同桌对白。第二晚也实测第四席[上菜结账](screenshots/ch1-four.png)。 |
| 接受 `accept` | 通过，64 项。去西南维修站，再去东南诊所。第二晚一次性 +12、医生信任 +1。重复搜索、交付和领奖均无效。 |
| 不介入 `refuse`、询问后婉拒 `decline` | 通过，分别 61、62 项。无物品、无奖励、无信任惩罚，仍见旧同事与结尾。 |
| 暂不调查 `later`、携带延期 `defer` | 通过，分别 63、71 项。前者保留进行中，后者第三天仍能交付并在当晚获奖，旧同事不重复出现。 |
| 住所与结束点 | 通过。照片、收音机、床、终端、白天往返均可用。第一晚目录锁定，第二晚打烊回家收到消息，打开[标题页](screenshots/ch1-record.png)后保存完成标记。 |
| 存档重载 | 通过。餐馆付款后、住所、携带零件、第二晚和章节结束后读档。另一次进程在取得零件后退出，新进程通过 Continue 恢复第二天并完成交付、营业和结尾，分别 43、22 项检查。 |
| 布局与输入 | Windows 图形运行实际画面为 2560×1440，中文接受、英文延期均通过。检查了首碗配料、多人对白、四席与电脑。已修正照片按钮覆盖对话、快速读档后收店变暗以及浏览器缺少勾号字形。 |
| 回归 | `restaurant_smoke` 142 项含旧版三日，`first_shift` 通过，`pointer_shift` 81 项，`counter_story` 62 项。覆盖旧键鼠移动、背包、错单、并行烹饪、读档和旧版经营。 |
| 导出 | Windows x64 和 Web 两份 ZIP 均解压校验通过。解压出的 Windows EXE 启动运行 110 帧后正常退出，未在发行版 EXE 中逐条重跑分支。Chrome 158 通过本地 HTTP 从[开店](screenshots/ch1-web-opening.png)到取得零件、[刷新读档](screenshots/ch1-web-resume.png)、交付、[第四席收款](screenshots/ch1-web-served4.png)和[结尾](screenshots/ch1-web-archive.png)。检查了 1152×648 及 [960×700 缩放](screenshots/ch1-web-scaled.png)。 |

### 复现命令

使用 Godot 4.8，在工程根目录执行。路线名可替换为表中任意一种。跨进程测试应选一个尚未使用过的测试槽。

```sh
godot --headless --import
godot --headless --fixed-fps 30 --quit-after 7600 res://tests/chapter.tscn -- --route=accept --zh
godot --headless --fixed-fps 30 --quit-after 7600 res://tests/chapter.tscn -- --slot=check_one
godot --headless --fixed-fps 30 --quit-after 7600 res://tests/chapter.tscn -- --slot=check_one --resume
```

## 边界与后续

- 维修站和诊所是原街区内的互动建筑，诊所前台代收。原先南侧的重复采集格合并到北侧，保留六种可采资源。只有自行寻找一条解法。换乘站仅说明关闭状态。
- 第一章采用第二晚结束，第三天只验证延期与日常循环。未实现完整结局判定、四项城市属性、家具成长、自动补货或后续章节。未增加正式人物背景。人物形象、台词、收音机曲子、初始资金 25、菜价和委托报酬均为原型内容。
- 已测路线没有发现阻断流程的错误。仍为单槽存档。未覆盖断电、磁盘满、任意手工损坏的存档、所有菜单组合、浏览器隐私模式、其他浏览器和手柄。音频只检查了播放状态，未做主观听感验收。下一步宜由作者试玩首碗指引和委托节奏，再决定是否需要第二种解法。
- 设计方向与剧情约束由项目作者提供，本轮代码、像素占位、对白初稿与翻译、自动测试和交付整理由 OpenAI Codex 辅助完成。保留此前的提交历史与本地输入配置。未上传或发布。
