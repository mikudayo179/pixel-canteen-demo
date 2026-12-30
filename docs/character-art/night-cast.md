# 夜班球迷与魏师傅的老搭档

[07 内场复核](../dining/README.md)保留原店门、碗灯和吧台，取消容易看成另一家店的独立整景。[四位球迷](../dining/17-four.png)沿用夜班桌和原人物。老搭档手里的饭盒不另叠一摞。[出场衔接复核](../continuity/README.md)后夜班专项 601 项通过，合成画面待作者复看。

2026-12-26 · [角色档案](README.md) · [五人动作试演](../night-cast/preview.html) · [后续缺口](roster.md)

![五人全身、坐姿和灰度对照](../night-cast/lineup.png)

从左至右依次是老四、不吃葱的熟客、卷袖球迷、针织帽球迷、魏师傅的老搭档。卷袖和针织帽是画面识别词，没有给两人加姓名或职业。老朋友、老搭档、来取三盒排骨的人沿用同一张脸。角色造型和表演待作者体验。

## 源稿和动作

| 分层原稿 | 帧数 / 片段 | 原尺寸下的识别点 | Godot 实录 |
|---|---:|---|---|
| [老四](../../assets/aseprite/fan_four/side.aseprite) | 264 / 33 | 乱发、青色折角运动衫。困意落在眼下和头的角度，听到动静会抬眼 | [咬筷](../night-cast/watch.gif) · [隔碗伸筷](../night-cast/borrow.gif) · [夹菜](../night-cast/fan_four-meal.gif) |
| [不吃葱的熟客](../../assets/aseprite/fan_box/side.aseprite) | 266 / 34 | 短发、方框眼镜、锈色背心。敲门时带空盒，坐下后放到桌上 | [伸筷](../night-cast/steal.gif) · [敲门](../night-cast/knock.gif) · [坐稳再问](../night-cast/last.gif) · [喝汤](../night-cast/fan_box-meal.gif) |
| [卷袖球迷](../../assets/aseprite/fan_roll/side.aseprite) | 266 / 34 | 短平头、宽肩、橄榄绿夹衣。先示意噤声，自己忍不住捂嘴 | [同桌](../night-cast/watch.gif) · [夹菜](../night-cast/fan_roll-meal.gif) |
| [针织帽球迷](../../assets/aseprite/fan_cap/side.aseprite) | 265 / 34 | 暗红帽、垂辫、蓝外套。侧耳看球，听到邻桌先抿嘴 | [再看一场](../night-cast/replay.gif) · [夹菜](../night-cast/fan_cap-meal.gif) |
| [魏师傅的老搭档](../../assets/aseprite/wei_partner/side.aseprite) | 299 / 39 | 花白鬓角、短髭、圆肩和旧棉夹克。谈到旷工时停了勺子 | [探头](../night-cast/peer.gif) · [舀肉](../night-cast/scoop.gif) · [递回](../night-cast/return.gif) · [要碟](../night-cast/dish.gif) · [码盒](../night-cast/pack.gif) · [喝汤](../night-cast/wei_partner-meal.gif) |

五套 80 × 92 分层稿共 1,360 帧、174 个片段。每人四组说话、四组倾听，各有站姿和坐姿。29 个专属动作见[表情和动作词表](../../assets/characters/expressions.json)。离线页里有 164 个单人片段，可以逐帧看、半速播放和复制提示。另 10 个夹菜、喝汤片段依赖场景餐具，放在营业试演看。

## 主线里的用法

[原文](../../assets/story/mainline.json)和[演出表](../../assets/story/story_directions.json)按未过滤的行对齐。7 场共 34 行有演出。借店、查物和装盒沿用原有状态。

| 场次 | 画面与连续性 |
|---|---|
| `boxes` | 两位徒弟和[球迷邻桌](../night-cast/watch.png)从开场同框，徒弟在门边，四碗面和座位一起右移。修一过来结账，不吃葱的那位向左伸筷。查到放映器，才有[老四举筷、三人同时转头](../night-cast/signal.png)。第三盒与放映器各自跟随查物状态 |
| `partner`、`oldbill` | 魏师傅身边先[坐稳拦筷](../night-cast/pair.png)，再舀肉。谈旧账的七句共享手中的勺子。到[递回那句](../night-cast/return.png)，逐帧交给桌面，下一句还在碗边 |
| `uniform`、`football` | 借店后只让[提盒的熟客敲门](../night-cast/knock.png)。未借店才有[老四向右伸筷](../night-cast/borrow.png)。两人去的都是邻碗，动手的人不同 |
| `ribs` | 老搭档先[要一只空碟](../night-cast/dish.png)。前两盒在案上，最后正确选择才[托起三盒](../night-cast/pack.png)。选错、回退和读档按已完成的步骤重画 |
| `projector`、`together` | [修一来借放映器](../night-cast/alone.png)时四人在楼上，店里不补人。再次同桌按下一场演出。指楼上、窗边挥手、递存片和比越位线等动作留给后续镜头 |

![举筷与回头](../night-cast/signal.gif)

| 坐稳拦筷 | 递回勺子 |
|---|---|
| ![拦筷](../night-cast/pair.gif) | ![递回勺子](../night-cast/return.gif) |

## 复用和验收

- [Aseprite 一键导出](../../assets/aseprite/README.md#夜班球迷和老搭档)复用现有步态、高凳、夹菜和喝汤检查。两套伸筷共用[邻碗轨迹](../../assets/aseprite/diners/night.lua)，分别调整目光和用时。身体、餐具和压住器具的手指分别绘制。
- [角色](../../counter/story_actor.gd)的 `sit_first` 在走到落点后先播放落座，`hold` 留住末帧。[演出](../../counter/story_cast.gd)只读当前场的 `inspect`。新增查物演出要核对物品原名、回退和读档。[邻桌与道具](../../assets/maps/diner/night_table.gd)读当前镜头，离开时清空。见[案例 25](cases.md)。
- [实机验证](../../tests/night_cast.gd)在测试存档进入主线，核对两种查物顺序、两条借店分支、旧账前的条件句、回退、存读档和转场清空。读导入图集核对左右两次伸筷的落点、勺子交接。游戏时间、现金、库存保持不变。
- 营业试演把五人分两轮临时放进原座位，覆盖进店、坐稳、对话、夹菜或喝汤、评价、起身和离开。第二次用 `--swap` 互换菜品。试演结束即恢复原名单。没有增加席位、正式订单或轮换，也没有给角色新增剧情。
- 本机 Aseprite 批处理两次，五份源稿、五张图集、五份帧表、对照图和预览索引共 17 个文件内容一致。Godot 图形运行通过 597 项检查，保留 9 张全屏截图和 18 段实机动图。浏览器离线打开后逐项切换 124 个动作按钮和站坐变体，验证 164 个片段、18 段实录及半速、暂停、重播。

在工程根目录使用 Godot 4.8 运行。录图时去掉 `--headless`，在 `--` 之后传入独立的 `--capture=截图目录` 和 `--steps=逐帧目录`。

```powershell
godot --headless --path . --fixed-fps 30 res://tests/night_cast.tscn
godot --headless --path . --fixed-fps 30 res://tests/night_cast.tscn -- --en --swap
```
