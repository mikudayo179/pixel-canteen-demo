# 层间食堂 · The Diner Between Floors

**V3.2.1 开发试玩版 · 英文私信与周三主线试演 · 2027.01.01**

[下载 Windows x64 试玩包（独立存档，推荐）](https://github.com/mikudayo179/pixel-canteen-demo/releases/download/v3.2.1-playtest.20270101/TheDinerBetweenFloors-V3.2.1-EN01-20270101-Windows-x64.zip) · [标准包、版本说明与校验值](https://github.com/mikudayo179/pixel-canteen-demo/releases/tag/v3.2.1-playtest.20270101) · [美术、音乐与剧本](assets/) · [开发文档](docs/)

《层间食堂》是一款用 Godot 4.8 制作的像素叙事经营游戏。你扮演陆闻，白天在街区采购、备菜，晚上在吧台接单、掌火、给客人上菜。收店后，在住所的电脑上查看账本、委托和记录。有些客人下次回来时，会提起你上一次替他们做的事。

![营业中的食堂与吧台食客](docs/screenshots/mainline-dining.png)

## 开始游戏

**Windows 试玩**　任选一个 ZIP，完整解压到新的空文件夹，双击 `TheDinerBetweenFloors.exe`。请勿混放两个包。每个版本只有一个存档，确认开新档会覆盖该版本的进度。

- **想开新档体验私信**　下载独立存档包，保留 EXE 旁的 `override.cfg`，选择「开始游戏」。进度单独保存在 `Diner_EN01_20270101`，与原试玩档分开。
- **想继续标准版存档**　下载[标准包](https://github.com/mikudayo179/pixel-canteen-demo/releases/download/v3.2.1-playtest.20270101/TheDinerBetweenFloors-V3.2.1-Windows-x64.zip)，选择「继续游戏」。沿用 `Bar Story Playtest`，旧档保留原有的本机片段。

**从源码运行**　用 Godot 4.8 导入根目录的 [project.godot](project.godot)，等待资源导入完成后按 F5。自行导出见[构建与归档说明](docs/Build.md)。

从主菜单选择「开始游戏」。接过钥匙、检查食堂，做出陶叔要的第一碗少盐汤面。次日可先赴约，也可先备货开店。

主菜单点 **English → Story demo** 可直接从周三林澄进店开始试演，不写入正式存档。英文已覆盖住所私信、旧档本机片段，以及从林澄见面到两个徒弟来店的六场主线。后续主线仍为中文。Windows 存档目录位于 `%APPDATA%\Godot\app_userdata\` 下，编辑器使用其中的 `食堂经营 Demo`。

## 怎么玩

| 场景 | 操作 |
| --- | --- |
| 街区 | WASD 或方向键移动，E 互动，也可点地面移动。B 查看背包，R 查看菜谱，M 配置今晚菜单，Esc 返回。 |
| 营业 | 点击客人接单、点击厨具备菜，可并行烹饪。点做好的一锅取餐，再按「上菜」。O 查看订单，空格把握火候。 |
| 对话 | E、Enter 或鼠标推进，数字键或鼠标选择。自动阅读会停在需要决定或动手的地方。 |
| 住所 | 点击物件，或用 A / D 移动后按 E 互动。Esc 或 × 关闭电脑。确认睡觉进入次日。 |

## 本版改动

- 切换到英文后，联系人预览、私信正文、可选回复、人物档案和周五回访都随语言切换。已回复的内容可切回中文查看，不会重新发送。
- 周三试演可选择只读编号或归还。两条路径的对白、选项、查物和阅读记录都有英文，继续沿用原有剧情分支。

## 私信与经营

- 新档首夜收店后，在住所电脑查看修一的私信。周三江岚会问周五吃面要不要预订。周五还款后，空手点她聊聊，她会接着你的回复往下说。
- 私信共有 7 位来信人、11 个话题，双方都显示头像。不读、不回也能继续营业。

本版沿用此前的经营调整。

- 首夜在烹饪时保留客人的盐量要求。缩短两次换客的空等，保留尝第一口与人物反应。
- 日常营业取餐后选中对应顾客。确认送餐后，可以看另一桌或安排下一锅。双锅并行、错送、取消收店和在途存档均已复测。
- 食材预览与实际扣料使用相同的预留判断。分装交付与只留预订会得到不同的回访。
- 调整街区交互热区、人物递餐与外带动作、出锅与到账提示音。保留当前五章、四个尾声及 15 首配乐。

本次 [Windows 构建与校验值](https://github.com/mikudayo179/pixel-canteen-demo/releases/tag/v3.2.1-playtest.20270101)使用 Godot 4.8。详见[私信说明](docs/终端闲聊工作语料/README.md)、[前版开发记录](docs/Main-20261230.md)和[隔离测试规范](docs/TESTING.md)。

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

[Windows x64 playtest](https://github.com/mikudayo179/pixel-canteen-demo/releases/tag/v3.2.1-playtest.20270101) · [Game assets](assets/)

Select **English → Story demo** to start at Lin Cheng’s Wednesday visit without saving. Private messages and the first six scenes of the Wednesday storyline are available in English. The rest of the main story is still in Chinese.

For a fresh playthrough, extract the **EN01** ZIP into an empty folder and keep `override.cfg` beside the EXE. To resume a standard playtest save, extract the standard ZIP into a separate folder and select **Continue**.

The Diner Between Floors is a narrative cooking and restaurant management game. Shop and plan the menu by day, then take orders, cook and serve at the counter. Customers remember what you actually served. Import `project.godot` in Godot 4.8 and press **F5**. Use the title screen to switch the interface to English.
