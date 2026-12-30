# 从六个角到末班车

[五人对照](../supper-cast/lineup.png) · [动作试演](../supper-cast/preview.html) · [制作速查](start.md) · [角色清单](roster.md)

按当前主线中的称呼和动作设计，外貌、身段和演法待作者审阅。沿用原剧本、分支和存档。五人均用 80×92 透明侧视画格。未占用日常轮换。

| 角色与可编辑稿 | 帧 / 片段 | 造型与动作依据 | 实机 |
|---|---:|---|---|
| [敞领口的同伴](../../assets/aseprite/open_collar/side.aseprite) | 273 / 34 | 硬翘短发、砖红夹克、浅色敞领。许平卸肩带时他接盘沿，谁点了什么由分支决定。上楼留牌，回来才扣紧 | [斜盘](../supper-cast/rim.png) · [分盘](../supper-cast/share.gif) · [货牌](../supper-cast/pass.gif) |
| [六点一刻提饭的人](../../assets/aseprite/meal_runner/side.aseprite) | 276 / 36 | 绿短衫、斜挎带和旧腰包。取饭时两摞一起走，答应捎话也没放下。看表、拍收条，另一条结局里空手坐着等 | [取饭](../supper-cast/pick.png) · [贴收条](../supper-cast/slap.gif) · [窗边](../supper-cast/unhurried.png) |
| [担保部主管](../../assets/aseprite/guarantee_chief/side.aseprite) | 211 / 28 | 灰鬓、窄肩、半框镜，先看六行匿名记录，再扶镜架。签名笔画跟笔尖出现 | [工位](../supper-cast/six.png) · [签字](../supper-cast/sign.gif) |
| [卖冻肉的](../../assets/aseprite/frozen_vendor/side.aseprite) | 213 / 28 | 短檐帽、厚绗缝外套。先比宽窄与高度，再弯膝、蹲稳、拉卷尺，等选择时仍保持蹲姿 | [门框](../supper-cast/tape.png) · [量门](../supper-cast/tape.gif) |
| [等车的最后一位食客](../../assets/aseprite/last_rider/side.aseprite) | 278 / 33 | 碎发、旧围巾、短棕外套。磕膝后试着挪进去，又回到看得见车的位置。第一班到时停筷，第二班离开 | [挪座](../supper-cast/seat.gif) · [用餐](../supper-cast/bite.gif) · [对坐](../supper-cast/stay.png) · [离店](../supper-cast/depart.gif) |

## 接入与复用

- [演出表](../../assets/story/story_directions.json)覆盖 13 场的 73 条人物提示。人物离镜的行保留空位。保留同伴与许平、提饭人与邱文海、末客与陆闻的同框关系。用 `python tools/character_brief.py 提饭人 --scene handoff --lines` 查看一场。
- 五人各有四个说话标签、四个听话标签，每个都能切换站坐，另有共 22 个专属动作。试演页可复制表情字段。实际调用仍按说话人、姿势和事件匹配，不把场次行号填进人物图集。
- [人物](../../counter/story_actor.gd)沿用 `enter_from` 与 `sit_first`。只对明确完成的接物、换座和离店写 `settled`。回退与恢复跳至末帧。离场的 `depart` 走到门后隐藏。货牌、饭盒、收条和签名由[场景道具](../../assets/maps/diner/supper_props.gd)按帧重建。桌边沾到碗沿和挡脸的处理见[案例 27](cases.md)。
- [基础检查](../../tests/actor_checks.gd)与夜班组共用表情、试餐、读档和录像。新批次只写自己的场次、接触点和分支断言。[本批测试](../../tests/supper_cast.gd)用隔离存档临时安排同伴、提饭人和末客轮换烤鱼与汤面。主管和冻肉商按访客处理。没有正式订单、自动上门或新结算效果。

## 验收

Aseprite 1.3.18.7 重开五份源稿，合计 1,251 帧、159 段。重复导出的源稿、五张主图、两张桌前后图、五份运行时帧表、对照图和预览索引共 19 个文件内容一致。在空目录展开五份短表，配回各自画稿重建，七张 PNG 和五份运行时帧表逐一比对一致。

Godot 4.8 下中文、英文换菜两轮各通过 542 项。逐场检查包含 101 场、795 个条件组合下的对白位置。保留 13 张全屏截图与 24 段实录。离线浏览器实测五个人物、113 个按钮及站坐变体共 153 个片段，支持逐帧、半速、暂停和重播。六段有真实餐具的夹菜与喝汤动作在游戏中验收。截图和实录见[目录](../supper-cast)。

按[隔离约定](../TESTING.md)进入测试工程后运行以下命令。录制时去掉 `--headless`，传入 `--resolution 1152x648`，在场景路径之后加 `-- --capture=全图目录 --steps=逐帧目录`。每次使用新的空目录。

```powershell
godot --headless --path . --fixed-fps 30 res://tests/supper_cast.tscn
godot --headless --path . --fixed-fps 30 res://tests/supper_cast.tscn -- --en --swap
godot --headless --path . --fixed-fps 30 res://tests/continuity.tscn
```
