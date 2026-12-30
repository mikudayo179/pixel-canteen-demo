# 层间食堂 · The Diner Between Floors

**V3.2.1 开发试玩版 · 2026.12.30**

[下载 Windows x64 试玩包](https://github.com/mikudayo179/pixel-canteen-demo/releases/download/v3.2.1-playtest.20261230/TheDinerBetweenFloors-V3.2.1-Windows-x64.zip) · [版本说明与校验值](https://github.com/mikudayo179/pixel-canteen-demo/releases/tag/v3.2.1-playtest.20261230) · [美术、音乐与剧本](assets/) · [开发文档](docs/)

《层间食堂》是一款用 Godot 4.8 制作的像素叙事经营游戏。你扮演陆闻，白天在街区采购、备菜，晚上在吧台接单、掌火、给客人上菜。收店后，在住所的电脑上查看账本、委托和记录。有些客人下次回来时，会提起你上一次替他们做的事。

![营业中的食堂与吧台食客](docs/screenshots/mainline-dining.png)

## 开始游戏

**Windows 试玩**　完整解压 ZIP，保留同一目录中的 EXE 和 PCK，双击 `TheDinerBetweenFloors.exe`。

**从源码运行**　用 Godot 4.8 导入根目录的 [project.godot](project.godot)，等待资源导入完成后按 F5。自行导出见[构建与归档说明](docs/Build.md)。

从主菜单选择「开始游戏」。接过钥匙、检查食堂，做出陶叔要的第一碗少盐汤面。次日可先赴约，也可先备货开店。

可从主菜单切换中英文界面。主线文本以中文为主。「主线试演」从周三进入，不写入正式存档。Windows 试玩预设使用 `Bar Story Playtest`，编辑器使用 `食堂经营 Demo`。在同一目录有进度时，可选「继续游戏」。确认开新档会覆盖该目录的当前进度。

## 怎么玩

| 场景 | 操作 |
| --- | --- |
| 街区 | WASD 或方向键移动，E 互动，也可点地面移动。B 查看背包，R 查看菜谱，M 配置今晚菜单，Esc 返回。 |
| 营业 | 点击客人接单、点击厨具备菜，可并行烹饪。点做好的一锅取餐，再按「上菜」。O 查看订单，空格把握火候。 |
| 对话 | E、Enter 或鼠标推进，数字键或鼠标选择。自动阅读会停在需要决定或动手的地方。 |
| 住所 | 点击物件，或用 A / D 移动后按 E 互动。Esc 或 × 关闭电脑。确认睡觉进入次日。 |

## 本版改动

- 首夜在烹饪时保留客人的盐量要求。缩短两次换客的空等，保留尝第一口与人物反应。
- 日常营业取餐后选中对应顾客。确认送餐后，可以看另一桌或安排下一锅。双锅并行、错送、取消收店和在途存档均已复测。
- 食材预览与实际扣料使用相同的预留判断。分装交付与只留预订会得到不同的回访。
- 调整街区交互热区、人物递餐与外带动作、出锅与到账提示音。保留当前五章、四个尾声及 15 首配乐。

本次 Windows 构建以 `1704120` 为源码基准。Godot 4.8 下 49 组回归通过，其中一条新档路线在图形窗口中按正常时钟完成主线，并在第 23 天继续营业。四个尾声均已验证。剧情、操作手感和混音待作者试玩确认。详见[本版开发记录](docs/Main-20261230.md)和[隔离测试规范](docs/TESTING.md)。

## 仓库导航

| 目录 | 内容 |
| --- | --- |
| [assets](assets/) | [地图](assets/maps/) · [角色图集](assets/characters/) · [分层源稿](assets/aseprite/) · [音乐](assets/music/) · [剧本](assets/story/) · [字体](assets/fonts/) |
| [counter](counter/) · [home](home/) | 街区与吧台场景、主线演出、住所与电脑 |
| [restaurant](restaurant/) | 经营、剧情状态、厨房、顾客及共用场景 |
| [tests](tests/) · [tools](tools/) | Godot 回归场景、剧本检查与打包工具 |
| [docs](docs/) · [legacy](legacy/) | 开发文档、历史资料与早期练习场景 |

## 项目资料

- [游戏设计](docs/GAME_DESIGN.md) · [剧情与原型区分](docs/STORY.md) · [主线与地图](docs/Mainline-Maps.md) · [人物](docs/CHARACTERS.md)
- [路线图](docs/ROADMAP.md) · [版本记录](docs/CHANGELOG.md) · [待办](docs/TODO.md) · [问题跟踪](docs/BUGS.md)
- [历史 V3.2.1 开发报告](docs/V3.2.1.md) · [作者试玩表](docs/Playtest-V3.2.1.md)

## 鸣谢

作者提供首夜原始剧本，确定人物、场景与玩法方向。OpenAI Codex 协助实现、测试与整理文档。音乐由乌鸦Producer 提供。界面使用 Noto Sans SC 字体子集。[音乐说明](docs/Music.md) · [音乐鸣谢](鸣谢.txt) · [字体授权](assets/fonts/NotoSansSC-OFL.txt) · [Godot 授权](https://godotengine.org/license/)

## English

[Windows x64 playtest](https://github.com/mikudayo179/pixel-canteen-demo/releases/tag/v3.2.1-playtest.20261230) · [Game assets](assets/)

The Diner Between Floors is a narrative cooking and restaurant management game. Shop and plan the menu by day, then take orders, cook and serve at the counter. Customers remember what you actually served. Import `project.godot` in Godot 4.8 and press **F5**. Use the title screen to switch the interface to English.
