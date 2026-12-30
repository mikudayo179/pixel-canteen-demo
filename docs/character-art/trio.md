# 罗骁、纪原与 M-08 的吧台试演

2026-12-26 · [三人动作页](../trio/preview.html) · [角色总表](roster.md) · [实机验收脚本](../../tests/trio.gd)

![第一排站姿，第二排近景手势，第三排核对明暗。左起罗骁、纪原、M-08](../trio/lineup.png)

## 人物与制作边界

对照历史交接档案 §08.1、剧本基线 N05、N07、N08 和 R186 五章稿。在本轮可见的正文、分支和工程主线中，尚未找到三人按名登场的场次。先做吧台侧身全身角色，保留站、坐两套表演。服装、机体结构、手势和小道具为这版演出设计，待作者看图。三人同场只在独立验收中出现。未添加主线对白、地图位置、日常轮换、经济规则或存档字段。

| 人物与源稿 | 远看轮廓和近看习惯 | 图集 |
|---|---|---|
| [罗骁](../../assets/aseprite/luoxiao/side.aseprite) · `luoxiao` | 街区帮派骨干。宽肩、深酒红短夹克和收紧的袖口。开口前理袖，见到熟人先欠身，再用一只手压一压，让对方慢慢讲。候选爱好留给后续剧本。 | 255 帧，33 段 |
| [纪原](../../assets/aseprite/jiyuan/side.aseprite) · `jiyuan` | 想做音乐的年轻维修工。翘发、蓝工装、卷起的黄袖和挂在颈边的耳机。平时手里不拿工具，查接头才捻起短线，等人时手指敲两下。 | 261 帧，33 段 |
| [M-08](../../assets/aseprite/m08/side.aseprite) · `m08` | 退役的商业服务机器人。旧奶油色机壳、青绿色检修盖、琥珀灯、双爪与橡胶脚垫。先移屏上的视线，再转头看门口。理平手里的票根。票根用途、称呼和等候对象均留白。 | 212 帧，29 段 |

三个图集均为 80 × 92 透明像素格，脚底锚点 (40, 85)，高凳锚点 (40, 57)。同目录的 `palette.lua`、`side.lua` 和 `config.json` 分别管理颜色、画法和节奏。运行时按稳定 ID 读取 `assets/characters/<id>/side.png` 与 `assets/characters/<id>/atlas.json`。同一 ID 供 [Person](../../counter/person.gd) 和 [主线角色](../../counter/story_actor.gd) 使用。

## 写新场次时怎样选表情

[动作页](../trio/preview.html)可选人物、站立或高凳，半速播放、暂停、拖帧并复制提示。先在主线布局里选好身份和姿势，再用 [表情字典](../../assets/characters/expressions.json) 中的中文名。每个表情都能站着或坐着演。说话者按 `voice` 匹配，听者另选。专属手势要求姿势相符。

| 角色 | 说话 | 听者反应 | 站姿手势 | 坐姿手势 |
|---|---|---|---|---|
| 罗骁 | 说定、探口风、劝缓、打趣 | 打量、认账、留心、听完 | 欠身致意、理袖 | 压掌、轻点桌沿 |
| 纪原 | 有主意、解释、改口、说笑 | 听见了、跟上、走神、琢磨 | 扶耳机、招呼 | 敲拍子、查接头 |
| M-08 | 报数、确认、一本正经、重述 | 接收、处理、等候、没听清 | 行礼、摊手示意 | 理票根、望门口 |

[实机反应帧](../trio/listen.png)对应的提示可在已有三人的演出布局中这样写。

```json
{"voice":"jiyuan","expressions":{"luoxiao":"打量","jiyuan":"有主意","m08":"没听清"}}
```

独立来访按 [试演](../../tests/trio.gd) 的 `_bar` 创建场景角色。M-08 仅复用走动、座位和对话。不要把它交给营业排班或下单系统。图集中不含夹菜、喝汤或评价，绘制时也忽略餐具。罗骁、纪原具备完整营业动作，目前只在验收中临时替换两位食客。

## Godot 实机记录

![吧台三人同场，罗骁轻点桌沿，纪原查接头，M-08 理票根](../trio/hands.png)

[进门落座](../trio/arrive.gif) · [站立招呼](../trio/greet.gif) · [吧台手势](../trio/counter.gif) · [望门口](../trio/door.png) · [一同离开](../trio/depart.gif)

| 实际营业状态 | 送到嘴边 | 清盘后 |
|---|---|---|
| [罗骁用餐](../trio/luoxiao-meal.png) | [夹菜](../trio/luoxiao-meal.gif) | [平静](../trio/luoxiao-rated.gif) |
| [纪原用餐](../trio/jiyuan-meal.png) | [双手喝汤](../trio/jiyuan-meal.gif) | [满意](../trio/jiyuan-rated.gif) |

### 本轮验收

- Aseprite 1.3.18.7 重开三份分层稿，合计 728 帧、95 段。核对步态、入座、起身、眨眼、表情差异和专用图层。两人的筷尖、手指与碗沿按合成像素验收。重复导出后 3 份源稿、3 张图集、3 份运行时索引、拼图和预览数据共 11 项 SHA-256 相同。
- Godot 4.8 隔离副本，中文和英文交换菜品各 320 项检查。三个座位分别跑 30、60、120 Hz。检查到座和离场事件、手势与姿势匹配、三人进出门间距，以及营业流程的实际交接、进食、评价、结算。M-08 同场试演前后余额、库存、订单量和来客数相同。
- Chrome 离线页实测 67 个动作选项，含站坐变体共 91 段。另四段为两个人的夹菜和喝汤，依赖场景餐具。页内含 8 段 Godot 实录动图。
- [手与碗的遮挡、进出门顺序](cases.md)已写入制作档案。后续若调整道具层次或站位，需重新录制对应实机片段。

## 复验

在工程根目录运行。日常重导使用现有分层稿，手动调整的源文件会保留。另存离线页时指定一个尚不存在的文件名。

```powershell
powershell.exe -NoProfile -ExecutionPolicy Bypass -File assets/aseprite/export-story-cast.ps1 -Trio
python tools/preview_chapter_cast.py --trio --standalone "$env:TEMP\trio-preview.html"
godot --headless --path . --fixed-fps 30 res://tests/trio.tscn
godot --headless --path . --fixed-fps 30 res://tests/trio.tscn -- --en --swap
```

用本机 Godot 可执行文件替换 `godot`。实录时使用分辨率 `--resolution 1152x648`，去掉 `--headless`，在场景名后加 `-- --capture=<截图目录> --steps=<逐帧目录>`。试演每次使用独立检查点。本轮验收另用独立用户目录，未写入玩家存档。
