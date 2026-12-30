# 01　屋顶装卸台与连廊口

《吧台故事》· R186 · 2026-12-25 · [地图总表](../Mainline-Maps.md) · [剧情来源](../STORY.md)

第四章，先让人一抬眼就能看见客梯上方的灯。第五章，灯暗下来，车开走后，右侧的票根留在暖光里。两次来的是同一个屋顶。下列摆位、光线、凹槽和步行范围为试排，待作者审阅。

| [无字构图 · 傍晚](01-composition.png) | [主线试演 · 真实对白框与查票面板](02-overlay.png) |
|---|---|
| ![傍晚停在定位线上的空车](01-composition.png) | ![两格已装饭，右下角留出两张票](02-overlay.png) |

[白天原尺寸](day.png) · [第四章正式界面](../screenshots/mainline-roof.png) · [先查第二张](08-second-first.png) · [夜里空台](night.png) · [试走到散热片前](walk-dusk.png)

## 走一遍

主线保留固定横景、原有翻页、选择和存档。试走另开 [roof_walk.tscn](../../tests/roof_walk.tscn)。本地交付目录为 `build/R186-Roof`，可打开 `index.html` 对照各分场、灰度与原尺寸，或在 Windows 运行 `RoofWalk.exe`。独立程序用 `BarStoryRoofWalk186` 用户目录，不接正式存档。

- 按左右键或点击移动。由客梯向右经过墙根、装车线、背风处，再折回客梯。横向范围 x25–341，脚底约 y128，留在车轮前方。连廊后方未开放。
- 按 1 回到白天，按 E 重看客梯跳号。按 2 调出傍晚的空车，连续按 E 依次试盒、装车、出票、发车。按 3 直接看夜里空台。H 隐藏或恢复提示，Esc 退出。
- 主线八场复用陆闻工作装。第四章只改一处旁白，陆闻站在墙边看跳号。第五章装车时让开试盒，查票时站在面板左侧，车走后在散热片旁等回话。敞领口的同伴尚无独立形象，保留对白和货牌。试走仍限一条水平通道。

## 画面与分层

[底图](../../assets/maps/story/roof_scenery.gd)、[独立物件](../../assets/maps/story/roof_layers.gd)和[切换逻辑](../../assets/maps/story/roof.gd)按 384 × 216 逻辑像素绘制。主线沿用三倍舞台。成图顶栏占 y0–61，对白框从 y406 开始。查物面板预留逻辑 x278–372、y30–98。车格在面板左边，票根从 x260 和 x287 起，平放 y108，查阅时仅对应的一张抬到 y101。

`RoofLayers.zip` 内含三张原尺寸合成图和 30 张同原点 PNG。按下表顺序叠放，时段前缀 0、1、2 依次表示白天、傍晚和夜里。同一物件的状态择一显示。

| 从后到前 | 本次新画的内容 |
|---|---|
| Deck | 三张空台底图。客梯、墙根、桥与楼缝、推箱横道、护栏磨痕、两道轮辙、双定位痕和连廊口。底图不带车、取饭柜、人物或字样。 |
| Window、Tag | 叫号窗与货牌分开。窗可用 WindowBlank 留空。Window0、Window1、0-Window 演示 24、25、26，只作跳两次的试号。TagClipped 表示已扣回。 |
| Windbreak | 散热片后层、灯与留给人物的坐位。 |
| 主线人物 | 陆闻在车后，脚底 y128。环境 PNG 单独导出。 |
| Cart 或 Loaded、Sample | 车架、轮子和双格共用同一移动层。左格一道凹槽，右格两道。单只试水盒独立。试走时陆闻走在车前。 |
| Ledge、Terminal、First、Second | 近沿、终端和两张独立票。票与对应车格共用凹槽图样，不依赖号码或颜色。 |
| ReturnPipe | 散热片前方回水管和阀门，靠近最右端时遮住身体的一小部分。 |

**复用**　沿用 [像素绘制工具](../../assets/maps/pixels.gd)、[主线舞台和界面](../../counter/mainline.gd)、[章节流程](../../restaurant/mainline.gd)、[分场数据](../../assets/story/mainline.json)、[人物层](../../counter/chapter_cast.gd)和陆闻原有横向动作。仅在屋顶停用通用饭盒和通用票据，其他地点仍走 [story_props.gd](../../assets/maps/story/story_props.gd)。周二首夜、相关分场的剧情和存档格式均保留。

## 八个分场

| 分场 | 画面时机和分支边界 |
|---|---|
| roof | 当众叫过旧名，送货时再选自己去道歉才到这里。客梯灯跳两次，回来还差三个，末句扣回货牌。画面无姓名、夜饭或车。 |
| cart | 周日只谈试送、线路和车位。汤锅只出现在收到的相片里。 |
| expand | 先空车，倒数第二句试水盒，末句装饭。梅姐那通电话可有可无，试盒与装车顺序相同。 |
| cargo | 车装好时两张票出现。到草稿时可以任意先看一张。查完仍由原来的两个选项分流。 |
| [short](09-short.png) | 只删掉问句。车已走，两张票仍在，可选择退钱或把号码转给领工。 |
| [ask](16-ask.png) | 两班分开问，等待回话。没有领工取饭或开格记录。 |
| refund | 两班各收自己的号。可从 ask 或 short 抵达。 |
| lost | 先发第一个号，后发第二个。23:58 是远端开格，午夜和零点一刻催号，半点才有相片。[20 号相片](../north/README.md)随终端放大，车不回屋顶。 |

## 复核

按[隔离测试方法](../TESTING.md)准备单独的工程、用户目录和空截图目录。运行 [roof.tscn](../../tests/roof.tscn) 时，带图形输出和 `--capture` 才会导出图层及执行图像检查。以下命令使用测试文档中的 `$g`、`$qa`。

```powershell
$shots = Join-Path $qa 'roof'
New-Item -ItemType Directory -Force $shots | Out-Null
& $g --path "$qa\project" --fixed-fps 30 --audio-driver Dummy --quit-after 1300 res://tests/roof.tscn -- "--capture=$shots" 2>&1 | Tee-Object "$qa\roof.log"
```

本轮 Godot 4.8 输出 `ROOF_PASS 94`，含人物遮挡、图层导出、两种查票顺序、上一步与恢复查看进度、分支切换和往返试走。灰度扫描按轮廓数出一槽和两槽。隐藏待机人物后，short 与 ask 的环境区域逐像素相同，未带入 lost 的记录。另跑主线 101 场、58 项检查和人物演出 350 项检查，均通过。候位距离、视线和构图待作者审阅。
