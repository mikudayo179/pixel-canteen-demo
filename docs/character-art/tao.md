# 陶叔 · 雨夜来吃老样子的回收师傅

[角色索引](README.md#人物索引) · [原尺寸](../tao/side-1.png) · [四倍站姿](../tao/side-4.png) · [透明全身四姿](../tao/scenes/transparent.png) · [试演表情](expressions.html#tao) · [实机记录](../tao/scenes)

![陶叔空手站立、进门亮出义手、站在拆解箱旁和背箱出门](../tao/scenes/lineup.png)

## 当前版本

| 项目 | 记录 |
|---|---|
| 身份和出场 | 稳定 ID `tao`，首夜键 `mint`。周二第一位客人，38 进店，358 离开。当晚可在私人终端查看联系人和他的发言。日常营业会换客，不能把首席固定成陶叔 |
| 版本与依据 | 2026-12-20，V1，基线 `418357d`。本次文字角色卡、[人物资料](../CHARACTERS.md)、[首夜中英文及分支](../../assets/story/tuesday.json)。没有另附陶叔立绘，沿用陆闻、林澄和江岚在店里的像素密度 |
| 作者指定 | 约 53 岁，下层城区男性拾荒者和废旧设备回收者。宽脸、短发花白、笑纹、胡茬。中等偏壮，肩厚，略发福。穿补过的回收膜雨披，有橙色反光条、旧工装、厚靴、工具袋。旧机械左手的关节缠有胶带，耳后有二手接收器。健谈、乐观，和街坊相熟。无武器、战斗装甲和夸张破损 |
| 本版选择 | 蓝绿色雨膜压在赭色工装上，湿亮的橙色横条沿两肩断开，腰边露出两只旧皮袋。接收器放在左耳后。拆解箱加小滚轮、拉杆和侧袋，用回收标签标明用途。保留原台词、分支、上菜、收款、入座和离场时序 |
| 取舍 | 只画真实出现的餐馆横向全身和终端裁切。原稿 51 句老板指门后，52 句陶叔拖箱，95 句坐着从侧袋取盒，355 句重新背箱。本版在门边卸下，拖至凳旁，箱子一直在伸手可及的位置。门后不再另画一个箱子。没有新增街区、赴约或住所出场 |
| 待作者体验 | 技术验证已完成。请重点看[负重落座](../tao/scenes/seat.gif)、[“卡了。”](../tao/scenes/stuck.gif)、[听林澄提醒](../tao/scenes/deny.gif)和[取餐盒](../tao/scenes/parcel.gif)。箱子停放位置、说话节奏及人物气质尚待作者评价 |

### 2026-12-21　最后一口汤

作者提醒复查主线喝汤动作。`finish_left` 的雨披挡住前臂，机械手又被碗遮盖。本轮把弯起的前臂放到雨披前，调整掌根，让胶带和金属指节能从碗底露出来。右手扶住外侧。原有碗的路径、动作时长、收单和续玩逻辑保留。[双人修改对照](../diners/soup.png) · [实机端碗](../tao/scenes/finish.gif) · [首夜画面](../tao/scenes/finish.png)

1,148 帧源稿与原稿逐层比对，只有第 168～183 帧的 `Far arm`、`Near arm`、`Palm`、`Alloy`、`Tape` 共 76 个单元变化。其余 20,248 个单元的像素和位置一致。`sip_check` 检查第 4～13 帧两手支撑和第 8 帧嘴边接触。A、B 英文、C 三线及 329 续玩已复跑。

## 怎样看他的动作

先看两肩和脚步。进门背着拆解箱，脚步短，厚靴从后跟压到前掌。拖箱时右手拉杆，机械左臂随步子摆。走到凳前，箱子从身后绕过去，承重脚先稳住，身体掉头、屈膝，坐稳后双脚先后上脚踏。起身先后放脚，再伸直膝盖。另看[坐下中段](../tao/scenes/lower.png)和[起身实录](../tao/scenes/rise.gif)。

![六个实机反应，取每段实录开头 39 个仿真帧](../tao/scenes/acting.gif)

上排为展示旧手、听见“他没问”后笑出声、试着活动指节。下排为说配送机不认人时摸脸、望着空位欲言又止、被林澄提醒后嘴硬。可对照[定格](../tao/scenes/acting.png)、[36 张代表帧](../tao/scenes/expressions.png)和[写稿提示](expressions.md#陶叔的四种姿势)。

- **左手。** 冷灰金属的外壳上留几处旧铆钉和金色胶带，右手是暖色皮肤。左向近侧画义手和接收器，右向把义手放到远侧。行走时远臂会经过身后，进门伸手、落座敲台和试指关节时让义手离开衣服的暗面。
- **眼神。** 对熟人打趣时先瞥一眼。听到“本地缓存”才突然抬头。林澄说到手腕，先低头看手，下一句“我没扛。”把视线挪开。短暂的眯眼留给笑、嫌咸和摸脸，等翻页的尾帧睁眼。
- **手上和台上。** 拆解箱是人物层。白色餐盒由侧袋取出，先随手、再滑过杯碗前沿，最后留在台面。水杯停在 x=213，汤碗左缘位于 x=223。碗由游戏绘制，端碗时沿原菜品图标的轨迹移动。[交接前后对照](../tao/scenes/handoff.png)左为初版，右为修正版，详见[案例 14](cases.md)。

## 源稿与接入

[可编辑 Aseprite](../../assets/aseprite/tao/side.aseprite) · [原始帧表](../../assets/aseprite/tao/side.json) · [透明图集](../../assets/characters/tao/side.png) · [独立餐盒](../../assets/characters/tao/parcel.png) · [运行时映射](../../assets/characters/tao/atlas.json) · [配置](../../assets/aseprite/tao/config.json) · [绘制](../../assets/aseprite/tao/side.lua) · [面部](../../assets/aseprite/tao/face.lua) · [色板](../../assets/aseprite/tao/palette.lua) · [表演](../../assets/aseprite/tao/acting.lua) · [时长](../../assets/aseprite/tao/acting.json)

源稿 22 层，1,148 帧，172 个标签。每格 96×88，行优先，32 列 36 行，透明图集 3072×3168，最后空 4 格。站立首帧从 y=5 至 83，高 79 像素，头高约 22 像素。身形比其他食客更敦实。头发、胡茬、表情、接收器与灯、雨披、反光条、补丁、前后臂、掌、金属、胶带、双腿、箱子和餐具分层。最近邻采样，无损导入。

| 入口 | 基准、事件和遮挡 |
|---|---|
| [人物节点](../../counter/person.gd)与[陶叔动画](../../counter/tao.gd) | `profile.id` 匹配才换图。Stage 参考倍率 3，Diners 位于台前。格内原点 (48,4)，脚底 (48,83)，椅面 (48,55)。由门口 (28,86) 走到 (56,88)，两格落差随路程分配。餐位 (250,88)，地面、椅面、脚踏分别为 y=167、139、158 |
| [首夜事件](../../counter/saeki.gd)与[道具](../../assets/maps/diner/props.gd) | [共用播放器](../../restaurant/pixel_track.gd)以移动距离推进步态。拖箱握点相对原点 (-21,45～47)，餐具触点约 (-21,20)，碗从 (-27,14) 抬起。第 7～18 帧由人物持盒，之后读 `slide`，停在 (150,104)。台上和手上共用第 18 帧裁出的 15×9 图像 |
| [私人终端](../../home/device.gd) | [联系人目录](../../assets/story/saeki.json)的角色与发言人相符时使用无箱站姿。52×52 窗口，最近邻放大 2 倍，中心向左移 3 像素保留接收器 |
| [表情词表](../../assets/characters/expressions.json)与[解析](../../restaurant/expressions.gd) | 依据稳定身份、说听关系和可用标签选择动作。未填、填错或不适用时回到当前姿势的普通动作。已有字幕直接加可选字段即可。移动、坐下及剧情手势优先 |

## 动作与实机验收

编号只用于查找本版事件。运行时读取状态和事件字段。表内“单次”表示播完停在尾帧或回到当前姿势，可以提前翻页。实际走动、抵达和交易继续由原场景控制。

| 场景 | 实际触发点 | 动作标签与帧数 | 退出条件 | 证据 |
|---|---|---|---|---|
| 门口 | 38 `enter mint`，背箱进门 | `enter_right` 16 | 到 x=56 后停步 | [进门](../tao/scenes/entry.gif) · [停步](../tao/scenes/doorway.png) |
| 背箱站立 | 门口等待和未指定的发言 | `arrival_right` 3、`hello_right` 4 | 台词、手势或移动接管 | [门口](../tao/scenes/doorway.png) |
| 左手与耳后 | 40 展示义手，41 回头听接收器 | `inspect_right` 10、`signal_right` 11 | 单次，信号只亮第 3、4 帧 | [义手](../tao/scenes/inspect.png) · [接收器](../tao/scenes/signal.gif) · [亮灯](../tao/scenes/signal.png) |
| 门边卸箱 | 51 老板指门后 | `unload_right` 13 | 箱轮落地，开始拖行 | [放下](../tao/scenes/unload.gif) · [续玩](../tao/scenes/continue-51.png) |
| 拖箱落座 | 52 `seat mint`，向右走 194 格，速度 85 格/秒，步幅 43 格 | `drag_right` 16、`sit_left` 22 | 直接从最后一步转向，坐稳后读当前字幕 | [全程](../tao/scenes/seat.gif) |
| 义手卡住 | 52 左手搁台、54 自嘲、57 活动手指 | `knock_left` 12、`shrug_left` 6、`flex_left` 12 | 单次，坐姿等待或翻页 | [咔](../tao/scenes/knock.png) · [卡了](../tao/scenes/stuck.png) · [指节](../tao/scenes/flex.gif) |
| 坐着聊天 | 未标注时等待、说话、听别人说 | `wait_left` 3、`speak_left` 4、`listen_left` 6 | 新台词、用餐或手势 | [笑出声](../tao/scenes/laugh.gif) · [关心江岚](../tao/scenes/care.png) |
| 上菜与反馈 | 84、87、90 三种盐量，94、152、247 继续吃，130 缓存 C 分支拿勺 | `taste_left` 12、`eat_left` 10、`spoon_left` 8 | 等实际出餐交接，吃面可循环，动作被台词或收碗打断 | [第一口](../tao/scenes/taste.png) · [少盐](../tao/scenes/mild.png) · [正常](../tao/scenes/pleased-en.png) · [多盐](../tao/scenes/salty.png) · [用勺](../tao/scenes/spoon.png) · [吃面](../tao/scenes/noodles.gif) |
| 取餐盒 | 95 `box`，左手从侧袋取出餐盒 | `parcel_left` 25 | 手持、滑行、台面三段只显示一份。翻页或续玩直接就位 | [实录](../tao/scenes/parcel.gif) · [手持](../tao/scenes/offer.png) · [续玩](../tao/scenes/continue-95.png) |
| 讲配送机 | 105 指餐盒，108 摸脸 | `indicate_left` 9、`cheek_left` 11 | 单次，收手 | [指向](../tao/scenes/indicate.png) · [摸脸](../tao/scenes/cheek.gif) |
| 收碗 | 327 有话没说完，329 `finish mint` | `unsaid_left` 6、`finish_left` 16 | 订单按原时机结束，保留图标到喝完。读档不重演 | [欲言又止](../tao/scenes/unsaid.gif) · [喝汤](../tao/scenes/finish.gif) |
| 起身 | 349 `cash mint` 后准备离开 | `rise_left` 15、`ready_left` 3、`talk_left` 4 | 站在凳旁，箱子在地面，等背箱 | [起身](../tao/scenes/rise.gif) · [续玩](../tao/scenes/continue-349.png) |
| 与林澄交谈 | 350～354，先听提醒，再嘴硬，最后应承 | `stand_wrist_left`、`stand_deny_left`、`stand_accept_left` 各 6 | 每句单次，站立不移位 | [我没扛](../tao/scenes/deny.gif) |
| 背箱告别 | 355 重新背箱，356、357 道别和点头 | `hoist_left` 16、`carry_left` 3、`bye_left` 4、`pack_bye_now_left` 6 | 背箱的普通待机和发言供无标注时使用，随后向左走 | [背箱](../tao/scenes/hoist.gif) · [续玩](../tao/scenes/continue-355.png) · [告别](../tao/scenes/farewell.png) |
| 离开 | 358 `exit mint` | `leave_left` 16 | 走到原出口 x=18，人物与工具箱一起移除 | [实录](../tao/scenes/leave.gif) · [离场后](../tao/scenes/exit.png) |
| 终端与设计稿 | 联系人和三条陶叔发言，另保留反向空手站姿作设计对照 | `idle_left` 3、`idle_right` 3 | 终端使用左向，关页后移除。右向未安排独立出场 | [终端](../tao/scenes/tao-device.png) · [源稿](../../assets/aseprite/tao/side.aseprite) |
| 说话和无声反应 | 18 种说话、18 种无声反应。门口、坐姿、站立、背箱各一套 | `door_…_right`、`…_left`、`stand_…_left`、`pack_…_left` 共 144 段，每段 6 帧 | 倾听与打量循环，其他单次。下一句重新判断 | [试演](expressions.html#tao) · [表演表](expressions.md#陶叔的四种姿势) |

表中举例的 6 帧表情已包含在 144 段内。加上其余 28 个动作共 172 段。首夜实机跨分支使用 32 种表情，57 处表情和 18 处动作标记。备用表演和无标注时的普通发言由测试和试演页复核，不代表每种搭配都有专属台词。

## 重导与验证

在工程根目录执行第一条命令即可按现有分层源稿重导，第二条更新试演索引。使用 `-RebuildSource` 前先保存手修副本，该选项会覆盖分层源稿。

```powershell
.\assets\aseprite\export.ps1 -Character tao
python tools\check_expressions.py --refresh
```

按[隔离测试](../TESTING.md)建立工程副本与独立用户目录。使用[陶叔专项](../../tests/tao.gd)拍摄中文 A 路线时可运行下列命令。省略 `--steps` 可只保留选定截图。

```powershell
New-Item -ItemType Directory -Path "$qa\shots-T","$qa\steps-T"
& $g --path "$qa\project" --resolution 1152x648 --audio-driver Dummy --fixed-fps 30 --disable-vsync --quit-after 30000 res://tests/tao.tscn -- --route=A "--capture=$qa\shots-T" "--steps=$qa\steps-T" 2>&1 | Tee-Object "$qa\tao.log"
```

| 2026-12-20 检查 | 结果 |
|---|---|
| Aseprite 1.3.18.7 | 重开源稿、像素与帧表逐帧核对、普通重导通过，源稿和 25 个输出文件一致。核对透明边缘、锚点、方向、重复帧、图层、握点、左右脚、眼白及单次尾帧。反测见[案例 14](cases.md)。复用的校验脚本也通过陆闻三个视图、林澄和江岚的旧稿检查 |
| Godot 4.8 Steam | 隔离项目重新导入。A 中文 1152×648、B 英文 1280×720、C 中文全屏 1920×1080 分别检查 65、61、61 个标记，合计覆盖 75 处。三线走完首夜、住所终端、赴约、跨日换客和回看，`SAEKI_PASS` 分别为 929、918、925 |
| 打断和恢复 | 分别在 30、60、120 Hz 检查 16 帧拖行、22 帧坐下、15 帧起身。在 180 个时刻打断取盒，活动手指时暂停。42、51、54、95、222、329、349、352、355、356 续玩，检查物品、位置、账本和已付状态 |
| 剧情与续写 | 去掉陶叔新增的可选提示后，353 条原事件与基线一致。独立副本插入 7 条临时事件，用相同编号测试新增反应、连续两次“思量”、未选分支和告别姿势。英文 A 路线实际多播放 6 处，`SAEKI_PASS A 941`。故意用听者“担心”作为发言表情时检查脚本拒绝 |
| 试演与回归 | 工程页和单文件页都验证四人 406 种有提示的搭配与 12 种普通发言，测试粘贴、复制、逐帧、重播、近景和六种屏宽。三条常规首夜、陆闻、林澄、江岚、旧章五线、旧吧台、跨进程续玩、三日营业、键盘及鼠标测试通过。未另做发行包，没有替作者填写体验结论 |

## 下次接手

先看[验收清单](preflight.md)、[错误记录](cases.md)和本轮实机片段。保留原有走路末步、双脚上踏的先后关系和义手自身左右。若后续剧情改为把箱子寄放门后，需一起改取盒、起身、背箱和相应续玩条件。新地点要重测步长与支点。
