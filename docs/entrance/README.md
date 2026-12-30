# 02　佐伯食堂门外与侧门雨棚

[首轮衔接复测](../map-review/index.html#7)　听过修一提醒才在侧门雨棚读头，否则仍在吧台。檐外通话与门铃后的正门分开标注。

《吧台故事》· R186 · [地图总表](../Mainline-Maps.md) · [剧情依据](../STORY.md)

| [门边桌无字构图](01-seat.png) | [侧门外 · 真实对白框与查物面板](../screenshots/mainline-reader.png) |
|---|---|
| ![门边桌望向换乘口和高架弯道](01-seat.png) | ![放平后还要照原样再读一次](../screenshots/mainline-reader.png) |

### 同一个门口，三条视线

正门用于 12 个整场和 outside、curtain、terms 的部分对白，具体随路线变化。屋檐和碗灯呼应旧门面，玻璃后能看到[原店](../dining/README.md)的吧台、三张凳子和厨房。街上看碗的空景保留作视线核对。

| 站街靠窗 | 斜跨两步 | 门内坐下 |
|---|---|---|
| ![街上看碗](front.png) | ![横移看里桌](diagonal.png) | ![坐下等车](seat.png) |
| 窗格之间能看清浅色碗沿和葱。抬起[案板](board.png)后，碗旁的小物被挡住。 | 近处碗沿挪到窗框边，里桌移出门柱的遮挡，椅背露在右窗。 | 视线越过低矮的伞桶，正对换乘口。再[往里挪一把椅子](inward.png)，木架遮住了等车的位置。 |

机位、干台深度、回水痕迹、交接台和遮挡是本轮环境试排，待作者审阅。首夜沿用周二原稿，周三以后按 [R186 分场](../../assets/story/mainline.json)演出。没有改动对白、选择、存档、人物素材、行走区域或闸机通行条件。门口的铜网只露在门框接缝上。

### 复用与补画

- **旧门面**　序章与接钥匙仍用 [storefront.gd](../../restaurant/storefront.gd) 的 [288 × 162 构图](old-shop.png)，以四倍显示。复用屋檐、碗灯、双窗、台阶和原有按钮。新增雨幕淡蓝投光、铜缝、机械铃与拉手。陆闻沿用原人物层的 (405,368) 锚点。文字板与 17:30 标记仍由界面绘制。
- **首夜和会面**　复用 [食堂内景](../../assets/maps/diner/interior.gd)、[台面与天气](../../assets/maps/diner/countertop.gd) 及 [会面场景](../../counter/appointment.gd)。19:40 雨夜窗外滚过冷光，周三会面保留干燥状态。广告没有固定文字。
- **主线横景**　[机位调度](../../assets/maps/diner/entrance.gd)、[室内与门面](../../assets/maps/diner/entrance_room.gd)、[门窗和遮挡](../../assets/maps/diner/entrance_joinery.gd)、[高架和车光](../../assets/maps/diner/entrance_street.gd) 为新画。沿用三倍舞台、原对白框、人物演出、查物按钮和[现有道具层](../../assets/maps/story/story_props.gd)。所有新景按 384 × 216 构图，动作留在 y21–134。侧门读头在 (175,110)，店内在 (245,111)，均避开右侧操作区。
- **交付**　本机 `build/R186-Entrance/index.html` 可切换三机位、分支截图、原尺寸和拆层。审图开关不改变游戏状态。`Entrance-Layers.zip` 包括同原点 PNG、三机位合成图与旧门面。实际运行由 Godot 绘制，不依赖交付目录。

### 分场核对

侧门复用林澄和陆闻的空手站姿。林澄独自跨出檐口，通话后两人回到正门镜头。修一只在[斜移看进右窗](12-diagonal.png)时露面。末晚从顾客的座位看向[桌对面的陆闻](23-supper.png)，洗好碗后留空桌。许平、梅姐和邱文海按现有演出表出场，提饭人和末晚顾客仍用道具和视角提示。

| 分场 | 画面随流程切换 |
|---|---|
| noodles、wrist、giveback | [说到葱](03-counter.png)时留在吧台，下一句直接[立案板](04-board.png)。选择前只有布包。[原件未读](10-unread.png)连布推回，收走后画面不留读头，直接进入 boxes。 |
| reader、outside | 听过修一提醒且选择读号才使用侧门。其余读号路线在[吧台内离线读](07-indoor.png)。先取机，首次八位，放平十位，复读仍十位。读数用道具层的光段表现，玻璃从不取样人物、号码或界面。出檐通话时干台上已无机器。 |
| boxes、curtain、lend、uniform | 保留原有同席和人物层。招牌亮起和斜移对应 curtain 的两句。借店成立才进入 uniform，不在常驻门面绘制制服。 |
| delivery、distant、ten、father_msg、invite、safe | 菜箱卡在门槛。收摊饭保留原吧台，卷门下的机位单独控制卷门高度，手拉门仍能独立开合。 |
| mei、page、call、own、terms | 折凳跟随梅姐的周六段落。陆闻拨号保留韩启明的通话人像。梅姐自己问时可见回门湿脚印。周日不留折凳。陆闻在门外与韩启明通完电话，进店后才见[梅姐和蛋](17-terms.png)。 |
| handoff、relay、leave_msg | [两份饭先到右窗交接台](18-handoff.png)，再决定捎话或留条。招工纸不写姓名，不自行指定日价。 |
| close、last | 案板已搬走。门拉到底，伞桶抵门，第一班到时桌上还有饭。第二班到时桌面清空，伞桶收进。随后关门、[尾灯转弯](25-tail.png)、[店灯熄灭](26-dark.png)。[中层闸机](gate.png)保持检修。 |

### 分层顺序

`layers` 内 42 张图的前缀为 front 正门、side 侧门、seat 反打。按表从后往前叠放，同名状态只选一个。人物、布包、读头、饭盒和业务文字独立于环境。

| 位置 | 图层 |
|---|---|
| 远处 | City 天际和高架，Traffic 车光与换乘口灯，Inside 玻璃后的店内或侧门凹位 |
| 门内 | Board 案板平放或立起，Door 手拉门，Reflections 反光。开门时选择配套的反光层 |
| 门框 | Frame 固定框、铜缝和雨棚，Shutter 卷门，Sill 门槛和地面 |
| 近处 | Furniture 桌椅、折凳、菜箱、交接台、纸条等按场次择一，Bucket 伞桶，Rain 雨帘，Shade 末晚熄灯后的暗部 |

### 复核

按[测试方法](../TESTING.md)准备隔离工程和单独用户目录。在图形模式运行 [entrance.tscn](../../tests/entrance.tscn) 可重取分层与画面。下面沿用测试文档的变量。

```powershell
$shots = Join-Path $qa 'entrance'
New-Item -ItemType Directory -Force $shots | Out-Null
& $g --path "$qa\project" --fixed-fps 30 --audio-driver Dummy --quit-after 2400 res://tests/entrance.tscn -- "--capture=$shots" 2>&1 | Tee-Object "$qa\entrance.log"
```

本轮图形专项 200 项通过，含角色切换、读头光段像素、顺序锁定、上一句与恢复进度、未读路线、折凳与交接、末晚开合和关门后两帧车光差异。另跑首夜 A/B/C、101 个分场主线回归、人物演出和屋顶测试。验收计数包含导出检查，视觉与摆位待作者审阅。
