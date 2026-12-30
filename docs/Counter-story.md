> 这是旧版试玩记录。当前正式入口、存档和操作请看[《吧台故事》开发与验收记录](Bar-Story.md)。

# 吧台故事 · 混合视角试玩

这是一晚、三位顾客的独立验证版。入口与原 V3 经营模式并列。试玩不写正式存档，返回标题后可以继续旧进度。

![邻座接话与底部对白](screenshots/counter-neighbor.png)

## 怎么玩

1. Godot 4.8 打开 `project.godot` 后按 F5，或解压 Windows 包，在 PCK 旁运行 `CounterStory.exe`。初始语言为英文。Windows 标题页左上可切中文，选 **吧台故事 · 试玩**（Counter story / Preview）。网页包解压后需要 HTTP 服务，网页默认英文。
2. 在[街区](screenshots/counter-street.png)点击种植架或摊位。也可用 WASD 或方向键走近后按 E。北边可以购物，B 查看背包，M 调菜单。想直接进店，保留初始菜单，点南侧发光的食堂入口。
3. [客人依次进门](screenshots/counter-arrival.png)时留意前任老板。对话可用鼠标点下一句，或按 Enter、E。结束后点击戴耳机的客人，选择「交谈」，再点橙围巾的客人。邻座听到的话会改变下一次问候。
4. 点[客人](screenshots/counter-guest.png)接单，再点「烹饪」或右侧厨具。选择菜品和可选配料，开始制作。进度在两道刻度之间时可再点厨具获得加成。出锅后点厨具取餐，点对应顾客，再点「上菜」。一次只能端一份。三个厨具可以同时工作。
5. 使用默认菜单时，可以试着给门边的顾客上一碗蘑菇汤。看一看[前任老板的回应](screenshots/counter-toast.png)，再找他聊聊。右上角「收店」显示[本晚账目](screenshots/counter-summary.png)，可留在店里，或确认回到标题。

夜间以鼠标为主，主角沿吧台自动走位。数字 1、2、3 分别操作炒锅、烤架和汤锅。B 打开背包，O 打开[订单](screenshots/counter-orders.png)，Esc 收起界面或打开收店窗口。对话期间 Esc 前进一句。

## 设计和复用

| 模块 | 实际职责 |
| --- | --- |
| `main_menu.tscn`、`main_menu.gd` | 新增预览按钮，原新游戏和继续游戏入口保留。 |
| `counter/street.tscn`、`street.gd`、`street_art.gd` | 继承白天场景，沿用 Player、寻路、市场、体力、库存和菜单。独立开启内存试玩，南门淡出，切换后沿用 GameState 的库存、菜单和现金。 |
| `counter/room.tscn`、`room.gd` | 左侧入口，中间三把固定座椅，工作人员在吧台后，右侧三个厨具。控制入座、点击、走位、旁听和收店。 |
| `counter/person.tscn`、`person.gd` | 五个独立实例。按人物分别处理走动、坐姿、手势、视线、用餐和转身。 |
| `assets/maps/pixels.gd`、`interior.gd`、`countertop.gd` | 用 Godot 绘制临时像素场景。384 × 216 的场景放大三倍，文字使用独立 UI 层。杯子、雨、炉火、蒸汽和食物可随事件或厨具状态变化。 |
| `counter/hud.gd`、`captions.gd` | 选择人物才显示人物操作，订单和背包按需展开。复用原对白逐字显示、音色和按钮，放到底部。 |
| `assets/story/counter.json`、`assets/story/english.json` | 前者存角色外观、点餐偏好和中英临时对白，后者存界面翻译。对白行依次为说话者、中文、英文、可选动作。修改对白不必改场景代码。 |
| `counter/service.gd` | 对三份需求做库存预留，用原 GuestOrder 匹配、评分和计算餐费，复用原烹饪场景、菜谱面板、食材消耗和记账。 |
| `tests/counter_story.tscn`、`counter_story.gd` | 使用隔离存档，向游戏视口发送点击，检查场景、对话、出餐和存档。 |

## 实测范围

Godot 4.8 stable。中、英文图形回放分别通过 41 项断言，包括日夜衔接、三人落座、前任老板避开、旁听改变问候、灯光动作、三厨具、错菜保留、三笔收款、特殊对话和回到标题。模拟存档在试玩前后哈希相同。对白框在 1152 × 648 下位于角色面部和食物下方，已核对截图。原版通过 142 项三日回归、81 项指针回放及首晚键盘回放，键盘回放完成 9 单。

Windows 包解压后启动程序并检查标题入口。另用引擎载入包内 PCK 检查两个场景。Chrome 158 从本地 HTTP 服务加载解压的 Web 包，实际点进街区、进入餐馆、给第一位客人做饭并收款。浏览器这次没有跑完整三单。没有在线发布，也没有开展真人可用性研究。

```sh
godot --headless --import
godot --headless --fixed-fps 30 res://tests/counter_story.tscn
godot --headless --fixed-fps 30 res://tests/restaurant_smoke.tscn
godot --headless --fixed-fps 30 res://tests/first_shift.tscn
godot --headless --fixed-fps 30 res://tests/pointer_shift.tscn
```

## 暂定边界

- 试玩是一晚固定座次，人物吃完可以继续聊天。时钟仅营造时间感，无等餐超时和强制打烊。想连续经营多天可返回原模式。
- 白天沿用小型采购街区，未扩展委托、地下市场、随机事件等城市内容。这个版本没有独立特写镜头、正式人物立绘或完整关系网络。
- 人物称呼、动作和两只茶杯的对白只用于测试。主角职业、过去经历以及这几人究竟有什么关系仍由作者决定。
- 项目作者提出混合视角、餐馆布局、人物关系方向和验收目标。OpenAI Codex 完成本次原型代码、临时绘制、示例对白、自动化回放和说明。沿用项目内素材、字体配置和临时合成音频，未导入参考作品的资源。
