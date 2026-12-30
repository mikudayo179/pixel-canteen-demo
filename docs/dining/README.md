# 07　佐伯食堂内场、窗桌与水槽

[进出、落座与起身实机对照](motion/README.md)

《吧台故事》 · R186 · [地图总表](../Mainline-Maps.md) · [正门与侧门](../entrance/README.md) · [剧情依据](../STORY.md)

| [无字构图](01-composition.png) | [实机对白与人物](02-overlay.png) |
|---|---|
| ![窗桌、店门和吧台](01-composition.png) | ![周日晚两碗汤](02-overlay.png) |

## 人物落脚与桌椅

[站位复核与九组前后对照](support/README.md)覆盖收空箱、煎饺、徒弟与四人桌、借桌后翻凳、取餐和量门。站客看脚底，坐客看座点，换成窗桌近景时连水杯、椅子与人物一起平移。主线临时座位每句重建，营业仍使用原三席。

## 营业时的台面遮挡

留在吧台上的饭盒、杯子和零钱随 `Stage/Counter` 绘制，`Stage/Diners` 的客人压住它们的近端。先用右席与中席同时有人时的[外带双盒](../map-review/index.html#31)核对脸侧，再查[装好第三盒](../map-review/after/boxes-packed.png)和[交付后的台面](../map-review/after/runner-served.png)。手持托盘、食客自己的碗和主线查物保持各自原层。恢复营业也沿用同一顺序。

## 同一间店

周二保留首夜原稿。周三约见沿用原来入口。主线仍在 384 × 216 舞台三倍显示，顶栏、对白与查物面板都用游戏原件。新机位和摆位待作者试读。

- [原吧台](07-original.png)保留原门、碗灯、三张凳子和右侧灶台。[林澄](09-lin.png)和[修一](10-owner.png)继续使用原站位。陆闻、林澄、修一的基准点分别为 (200,56)、(165,88)、(248,87)。林澄说起碗里的葱时[留在店内](../entrance/03-counter.png)，下一句[立案板](../entrance/04-board.png)。
- [内桌](05-inner.png)沿用夜班客人的桌子和角色层。[四人同桌](17-four.png)时，镜头仍对着原吧台。先查[第三盒](13-box.png)或[放映器](14-projector.png)都可以。
- 窗桌向左多看 100 个逻辑像素，原吧台整体右移，门和碗灯仍能认出。对照[从街上看窗](08-street.png)、[借桌时的制服](04-coat.png)和[水槽空景](03-sink.png)。街景是核视线用的空景，实际借桌时只在窗桌放蓝制服，最后一位客人走后才到水槽。
- 水槽接原来右侧的厨房和沥水架。左边出口保留卷门，[半开见鞋](20-wait.png)，[落到底](21-down.png)遮住鞋。陆闻和许平在横坐标 258、304 一带共用一只花盘。复用托盘与伸手的现成帧。

## 前后句和分支

| 段落 | 画面核对 |
|---|---|
| reader / giveback | 听过提醒并选择读号才去侧门。未读原件连布退回。店内保留原查物锚点。 |
| boxes / uniform / together | [魏师傅站在徒弟中间](11-gap.png)，两人让开后她才[入座](12-crew.png)。[邻桌球迷](../continuity/boxes-before.png)从开场就坐在旁边。借桌才有[制服](15-blue.png)及[翻凳](16-turned.png)。没有借桌时保留四碗无葱面。 |
| ribs / dumpling | 装对才出现[脆骨](18-pack-1.png)、[浇汁](18-pack-2.png)、[另装一碟汁](18-pack-3.png)。[饺子盘](19-tilt.png)随端出时机倾斜。 |
| wash / price | [冲洗](22-rinse.png)后只谈价，花盘[倒扣上架](23-rack.png)，[次日仍在](24-next.png)。 |
| water / plate / return_plate | [谈起当年](25-water.png)，[两人接盘](26-hands.png)，[倒水](27-spill.png)，带走后才有[送回](28-return.png)。手、沥水架与水槽按同一份状态显示。未给旧回信补取件结论。 |
| sunday / hour / clock | 两头对坐，瓜子分堆再[拢回](29-gather.png)，[还剩九分钟](30-hour.png)才要答复。 |
| 尾声 | A [留个位子](31-waiting.png)，等饭的人未指定身份，未借用其他角色。B [菜单背面](32-menu.png)只留价目笔迹。C [梅姐看鞋扣](33-buckle.png)。D [撤案板留两副碗筷](34-last.png)，接门口等车。 |

## 复用、补画与验收

复用[室内](../../assets/maps/diner/interior.gd)、[台面](../../assets/maps/diner/countertop.gd)、[夜班餐桌](../../assets/maps/diner/night_table.gd)、角色和原有选择。补画[窗墙、桌椅、水槽与卷门](../../assets/maps/diner/dining_room.gd)和[分层物件](../../assets/maps/diner/dining_items.gd)。[机位调度](../../assets/maps/diner/dining.gd)按当前分场、演出提示和已有查物记录还原，不新增存档字段或操作。

本机打开 `build/R186-Dining/index.html` 可切换 36 张空景与实机图、门面和滑椅的 5 张对照、23 张独立图层及一倍尺寸。`Dining-Review.zip` 离线解压后打开同名页面，`Dining-Layers.zip` 只含透明图层。复核图层的摆位由预览页控制，游戏直接用 Godot 绘制。

Godot 4.8 隔离工程通过[食堂专项](../../tests/dining.gd)图形模式 84 项、无图形模式 61 项。另通过门面 200 项、值班室 131 项、影院 110 项、章节人物 451 项、主线人物 1687 项、夜班人物 601 项、主线 101 场和首夜 A/B/C。图形计数包含导出检查。自动核对覆盖上一句、恢复、两种查物顺序、错装和分支互斥，镜头节奏与摆位仍待作者确认。
