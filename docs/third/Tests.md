# 实机与回归 · 终端和五章

第三轮 · 本地 main 的隔离副本 · Godot 4.8 stable Steam · Windows

**最终运行 64 次，退出码全部为零。** 逐份检查结束标志和完整日志，无 ERROR、WARNING、FAIL。含重启交接的一对进程、原速抽样及重复路径的图形版与无窗口版。这个数字表示启动次数，剧情自检另有三十轮。另做隔离导入、静态索引和浏览器检查。

## 玩家能走完的路径

都从新档选周三先营业进入。夜数取测试从第二次营业到结局的 NIGHT 数，首夜另算。最早的 17 晚路线在第 18 天到达结尾。未读路线的档案栏表示已可见，实际没有打开。下表据运行日志逐档提取，重复的图形版和无窗口版只列一行。

|路线参数|最后一幕|收店主线夜|读完集数|回复|档案|
|---|---|---|---|---|---|
|nochat|自己的名字|21|0|0|18|
|other|自己的名字|21|24|10|18|
|ask|灯火依旧|21|24|10|18|
|trade,late|没有招牌的交易所|17|24|10|17|
|ask,trade,other|最后一晚|20|24|10|18|
|skip|自己的名字|21|22|9|18|

- nochat 关灯后直接睡。第 2 晚 noodles、第 3 晚 boxes，后续逐夜检查新段落，结局后才单纯营业。没有把未读算成已解锁全部续集。
- other 每晚看，选第二项。ask 走另一组正文选择，闲聊选第一项。在两条回访线上实际点修一、陶叔、林澄、江岚。看陶叔手腕的五句在先，江岚先说两份钱。
- trade late 跳过八晚。第九晚 10 个入口，6 个续集随阅读开启。右侧两条当晚更新对应高个子与老搭档、韩启明。留桌一线没有借桌后的敲门者。补读前周四周五交谈均未消费回访。
- skip 一直读，周四周五提前收。没有手腕插话，也没等到补账。第九晚可读 15 集，后期总计 22。上次面钱未付，续篇确实缺席。
- 先赴约、先经营、取消后再约和迟到由 immersion 与旧表 saeki 分别核对，A / C 部分路径只验到指定节点。四个正式结局由 B 的不同主线选择验证。四条暂歇重谈单跑，排除当晚重复营业和重复电影。B 另走 v1、v2、英文界面和 263、408 两个首夜游标。

## 原速片段与真实界面

图形模式为 1152 × 648、OpenGL 3.3、RTX 4080 SUPER，窗口在屏幕外取游戏帧。自动按键、按界面按钮、移动和选择。按字数留读时，原速段不用固定步进和时间缩放。引擎上限 30 帧，真实计时 539.453 秒，310 次断言。此时长用于核对动作顺序，不能代表人的自然阅读速度。

|实测位置|运行时间|观察|
|---|---|---|
|黑底独白末页、到门口|00′12″、00′13″|三行完整，门口停住后才绕到吧台|
|收店、回家提示|06′07″、06′10″|电脑亮灯，床仍可点|
|修一的选择与答复|06′18″、06′22″|选择前停住，续读与回复独立|
|睡眠、绿夹克回店|06′45″、06′53″|首夜读完落盘，次日先上拌面|
|修一回应|07′10″|主动交谈才说给我留凳子|
|周日谈价、按钟或按趟|07′17″、08′27″|从这里切入单独的后期免存片段，三人和选项同框|
|送鱼人回程|08′53″|等一小时只领回程车钱。试演前后检查点字节相同|

原速样本包括新档、五位首夜客人、首次关店、两则闲聊、读资料、睡觉、次日晚再开店及独立后期片段。其余完整路线用固定步进加速。后期独立片段从带有约定的周日报价开始。没有把它当作从第二天直接跳到结尾的正式游玩。声音驱动为 Dummy，检查过音乐状态，未评听音质。未做导出、手柄、Web 或外部玩家盲测，外部玩家和作者评价均未采集。

## 复现、修订与技术验证

- 基线为 ce051e8，原工作目录另有图标文件，按原样保留。先在隔离副本用 B 线开店到第九天，在住所分别开交谈摘记、人物档案，见到“明早十点五十”和“我来吃早饭”。旧界面图由原程序加截图观察点取得，旧线本身达到 IMMERSION_PASS。旧档与本轮用不同测试检查点。
- 首先只做修一三集。早期跨日回放发现三盒饭查物走不下去，补齐旧检查点已查物的路线重建。重跑原型在两条路线分别有 489、493 项断言，实际读、回店和保存后才铺开其他人物。后来做全套落盘与中断验证。
- 终端专项各 105 条。包含一个新闲聊的 E 直达与点击即将消失的提示后走远路，合并、只读一项、只有档案、只有委托、余额与库存静默、睡眠确认让位、关机时不重弹、读完清灯。浏览目录不消耗，未回答退出不代答，数字键选完未读到底可接回，旧集重看不改钱和回复。
- 用两次独立启动验证冷重启。第一次答第二项后退出，第二次收到磁盘检查点，仍是第 6 行偏移、第二项，只有未读灯。异常答案、意外字段和旧 mail_read 不会造出完成度。旧档迁移与分支极值用定向布景复原，未拿真实玩家档测试。
- 资料逐条核验读号和归还、实际交付与缺料和未交、借桌与留桌、拒谈和十分钟、只捎平安与邀电影。再回到较早的正式档，先前试过的许平名字、剧情和回复不会带回。终端不参与读档前的独立主线试演。
- 键盘向下滚过长目录，回车进档，退格回原滚动位置，Esc 回电脑，点击遮罩不操作床。复核中文换行、头像和英文按钮。纠正了部分头像位置和绿夹克动作选择。新增可选正文与档案仍用中文，英文壳不能视作全篇英译。
- 发现三盒饭、球迷、空箱和报价等改稿后会漏人物，修正 10 处演出匹配文本。continuity 遍历 101 场、含分支 795 行。独立执行 python tools/story_audit.py 枚举出 32,640 条结构路径，其中 15,360 条为暂歇。静态枚举不计入实机通关。
- 中间失败也已回查。旧测试把没有有效答复的集标成已读，改用完整答复构造，并单测坏数据。原速截止在后期试演，旧驱动曾继续要求第二夜收店而报错，现仅在 live 采样结束时停止。完整收店测试继续运行，仍覆盖重谈。

## 工程定位

|改动|位置|
|---|---|
|序章、首夜、五章、兼容分歧、英文对应、行首演出|assets/story/saeki.json、supper.json、mainline.json、mainline.gd、english.json、story_directions.json|
|24 集与 18 份人物资料、解锁、旧档恢复|assets/story/evenings.json、notebook.gd、chapter.gd|
|主动回访、归家提示与终端|counter/daily.gd、home/apartment.gd、home/device.gd|
|存档与新界面专项、跨日回归|tests/terminal、tests/evenings、tests/immersion.gd、tests/saeki.gd、tests/service_story.gd|
|接续信息|docs/immersion/START.md、night.md、player-scenes.md、docs/STORY.md、docs/GAME_DESIGN.md、docs/UI-GUIDELINES.md、docs/TESTING.md、docs/TODO.md|

## 逐次运行清单

每行对应 tests 下同名场景。除原速外使用 --fixed-fps 30 和 --quit-after 60000。图形运行另附独立截图目录。具体命令按 docs/TESTING.md 建隔离工程后运行。重启验证要先 first 再 resume。

|场景|模式|附加参数|结束标志|
|---|---|---|---|
|evenings|无窗口|--other --trade --ask --route=B|IMMERSION_PASS B nights 20 最后一晚 583|
|evenings|无窗口|--ask --route=B|IMMERSION_PASS B nights 21 灯火依旧 601|
|evenings|限速 30|--live --realtime --route=B|LIVE_PASS 539453ms 310|
|evenings|图形|--other --route=B|IMMERSION_PASS B nights 21 自己的名字 594|
|evenings|图形|--late --trade --route=B|IMMERSION_PASS B nights 17 没有招牌的交易所 495|
|evenings|无窗口|--nochat --route=B|IMMERSION_PASS B nights 21 自己的名字 450|
|evenings|无窗口|--skip --route=B|IMMERSION_PASS B nights 21 自己的名字 602|
|evenings|无窗口|--late --trade --route=B|IMMERSION_PASS B nights 17 没有招牌的交易所 495|
|terminal|无窗口|--first|RESTART_SAVED 6|
|terminal|图形|--en|TERMINAL_PASS 105|
|terminal|图形|默认|TERMINAL_PASS 105|
|terminal|无窗口|--resume|RESTART_PASS 4|
|terminal|无窗口|默认|TERMINAL_PASS 105|
|immersion|无窗口|--v1|IMMERSION_PASS A 119|
|immersion|无窗口|默认|IMMERSION_PASS A 328|
|immersion|无窗口|--ask --pause=ask --route=B|IMMERSION_PASS B nights 21 灯火依旧 473|
|immersion|无窗口|--ask --pause=short --route=B|IMMERSION_PASS B nights 21 灯火依旧 473|
|immersion|无窗口|--ask --pause=stop --route=B|IMMERSION_PASS B nights 21 灯火依旧 473|
|immersion|无窗口|--ask --pause=sublet --route=B|IMMERSION_PASS B nights 21 灯火依旧 473|
|immersion|无窗口|--trade --ask --route=B|IMMERSION_PASS B nights 20 最后一晚 459|
|immersion|无窗口|--ask --route=B|IMMERSION_PASS B nights 21 灯火依旧 470|
|immersion|无窗口|--en --route=B|IMMERSION_PASS B nights 21 自己的名字 466|
|immersion|无窗口|--line=263 --route=B|SUPPER_PASS 263 B 291|
|immersion|无窗口|--line=408 --route=B|SUPPER_PASS 408 B 291|
|immersion|无窗口|--trade --route=B|IMMERSION_PASS B nights 17 没有招牌的交易所 438|
|immersion|无窗口|--v1 --route=B|IMMERSION_PASS B nights 21 自己的名字 287|
|immersion|无窗口|--v2 --route=B|IMMERSION_PASS B nights 21 自己的名字 497|
|immersion|无窗口|--route=B|IMMERSION_PASS B nights 21 自己的名字 466|
|immersion|无窗口|--trade --route=C|IMMERSION_PASS C 327|
|immersion|无窗口|--route=C|IMMERSION_PASS C 335|
|chapter|无窗口|默认|CHAPTER_PASS accept 64 checks, day 2|
|chapter_cast|无窗口|默认|CHAPTER_CAST_PASS 586 checks|
|cinema|无窗口|默认|CINEMA_PASS 44 checks|
|continuity|无窗口|默认|CONTINUITY_PASS 101 scenes / 795 lines including variants|
|counter_story|无窗口|默认|COUNTER_PASS 62   day=2 wallet=86 sales=59 map=underground|
|depot|无窗口|默认|DEPOT_PASS 41 checks|
|diners|无窗口|默认|DINERS_PASS 697 checks|
|flashbacks|无窗口|默认|FLASHBACKS_PASS 1332 checks|
|jiang|无窗口|--route=B|SAEKI_PASS B 786|
|ledger_cast|无窗口|默认|LEDGER_CAST_PASS 581 checks|
|lin|无窗口|--route=B|SAEKI_PASS B 334|
|luwen|无窗口|默认|LUWEN_PASS 73|
|mainline|无窗口|默认|MAINLINE_PASS 101 scenes / 70 assertions|
|map_links|无窗口|默认|MAP_LINKS_PASS 53|
|night_cast|无窗口|默认|NIGHT_CAST_PASS 750 checks|
|office|无窗口|默认|OFFICE_PASS 47 checks|
|reading|无窗口|默认|READING_PASS 29|
|residence|无窗口|默认|RESIDENCE_PASS 37 checks|
|roof|无窗口|默认|ROOF_PASS 83 checks|
|saeki|无窗口|默认|SAEKI_PASS A 212|
|saeki|无窗口|--route=B|SAEKI_PASS B 210|
|saeki|无窗口|--route=C|SAEKI_PASS C 212|
|service_story|无窗口|默认|SERVICE_STORY_PASS 454|
|shuichi|无窗口|--route=B|SAEKI_PASS B 888|
|station|无窗口|默认|STATION_PASS 14 checks|
|story_cast|无窗口|默认|STORY_CAST_PASS 2140 checks|
|story_resume|无窗口|默认|STORY_RESUME_PASS 44|
|street_ui|无窗口|默认|STREET_UI_PASS 26 zh|
|supper_cast|无窗口|默认|SUPPER_CAST_PASS 632 checks|
|tao|无窗口|--route=B|SAEKI_PASS B 967|
|title_menu|无窗口|默认|TITLE_MENU_PASS 28|
|trio|无窗口|默认|TRIO_PASS 500 checks|
|verification|无窗口|默认|VERIFICATION_PASS 8 checks|
|window_cast|无窗口|默认|WINDOW_CAST_PASS 587 checks|
