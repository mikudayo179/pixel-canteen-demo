# 03　旧港货栈与核账桌

[首轮衔接复测](../map-review/index.html#13)　after_c 上方第六天对应到栈、翻面和背签。pages 显示第七天，results 标后来，回退跟着账页复原。

《吧台故事》· R186 · [地图总表](../Mainline-Maps.md) · [分场原文](../../assets/story/mainline.json) · [本图语料](../map-briefs/逐图语料/03_旧港货栈与核账桌.txt)

| [无人无字构图](01-composition.png) | [周三晚八点 · 实机界面](02-overlay.png) |
|---|---|
| ![双份饭与凭条试排](01-composition.png) | ![陆闻在核账桌左边](02-overlay.png) |

[原尺寸空货栈](hall.png) · [正式流程](../screenshots/mainline-depot.png) · [桌面空白正反面](mixed.png) · [翻面前](05-face.png) · [翻面后](06-back.png) · [回执](08-results.png)

## 两道视线

二层卸肩架在左上，留出两人交接的位置。脚下是货架，得沿右侧上段梯走到平台，折回一层，再从磨损的过道去叫号灯下。核账桌正对另两张桌，只有椅背和工作灯遮住局部，没有隔墙。近处能看清的字也能被邻桌看见。两处都是固定机位，没有代签键、新通路或碰撞。

384 × 216 逻辑像素，最近邻三倍显示。窄边标记、背签与结果位于对白框以上。核账桌没有新增查物面板。无字构图把两沓纸和两份饭放在一起核对空间，正式演出按时间拆开。换肩架、货箱绑带、白纸标记、印章和局部站位都属于补景试排，待作者审阅。

## 分场与互斥关系

| 分场 | 画面 |
|---|---|
| noodle、number、page、own | 保留食堂和门口机位。[错过叫号](09-number.png)和隔桌辨字都由梅姐讲述。 |
| agent、depot | 先交接旧案，再签两份代理。周三桌角有热饭。[桥西结到十四、南库从十五起](03-month.png)，一处和两处缺口分别跟随两张纸。周四早上两种消息都不显示背签。 |
| after_c | [第六天两盒饭](04-arrival.png)，白签标出一盒不要葱。旧经手人要求翻过来时仍是正面。再按一次 E，两张纸依次翻面，横向靠拢后合圈。背面上栏按整班计等车钱，下栏错开表示另存要分班。背签只画笔迹，不显示姓名。 |
| after_c、shoe | 只出示[两份授权页](pages.png)。各人自己核身，陆闻不在这幅特写中。下一句一张有圆章，另一张折角退回。结尾回到食堂。 |
| after_b、tang | B 线仍在食堂回述。管钱的和轮班代表都签过才交[整册](book.png)，[值班回函](reply.png)只有单号。私谈并坦白后才有[许平的早餐桌回述](10-tang.png)。桥下报重后由许平选择老唐调单，许平自己拆信、回绝接续。[床边](bunk.png)与[放下帐子](private.png)仅为局部审图，纸上没有可读姓名。 |

## 复用与分层

- 沿用[主线流程](../../restaurant/mainline.gd)、[现有舞台、陆闻站姿与说话](../../counter/mainline.gd)、[像素工具](../../assets/maps/pixels.gd)。没有新增人物动作。梅姐、原经手人、另一位申请人和老唐没有借用其他人物形象。
- 新画[工作区与桌面](../../assets/maps/story/depot_room.gd)和[纸面、饭盒与回函](../../assets/maps/story/depot_paper.gd)，由[机位调度](../../assets/maps/story/depot.gd)读取当前分场和已过滤的进度。前进翻面用时约 0.82 秒，回退、跳过和恢复直接落到目标状态。原剧情、选项与存档结构不变。
- 本地打开 `build/R186-Depot/index.html` 可看原寸、灰度、逐帧和拆层。`Depot-Layers.zip` 含 28 张同原点透明或底图 PNG，`Depot-Review.zip` 解压后打开首页。游戏不依赖这些文件。

| 组合 | 从后到前 |
|---|---|
| 货栈 | hall-Hall、Loft、Call、Tables、Lamp，现场人物，Table。arrival-MealA、MealB 和 supper-West、South 按分场取用。 |
| 桌面 | blank-Desk 为底。month 为纸沓和独立日期，blank 为散页正面，reverse 为并齐的背面和独立笔迹，face 为两只近景饭盒。 |
| 收件 | C 用 pages 两张纸，只有结果揭晓后才叠 results-Results。B 的 book-Bundle 和 reply-Reply 单独看。 |
| 床边 | bunk-Bunk 上叠 private-Curtain。 |

## 验收

按[隔离测试方法](../TESTING.md)准备工程与独立用户目录。在测试工程运行下列命令可重取截图、原尺寸合成图、图层及 25 帧翻单过程。

```powershell
$shots = Join-Path $qa 'depot'
New-Item -ItemType Directory -Force $shots | Out-Null
& $g --path "$qa\project" --fixed-fps 30 --audio-driver Dummy --quit-after 700 res://tests/depot.tscn -- "--capture=$shots" 2>&1 | Tee-Object "$qa\depot.log"
```

Godot 4.8 [货栈专项](../../tests/depot.gd)图形模式 116 项通过，含导出检查。无图形模式 41 项通过。主线 101 场、人物 350 项、屋顶 94 项、门外 195 项和首夜三条路线均通过。自动检查覆盖显示状态、翻面中断、回退、直接恢复、机位和像素，构图仍待作者审阅。
