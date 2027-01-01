# 试玩构建的验证方法

## 当前 main 的默认验收入口

先按下文隔离存档，在副本运行标题画面，选「开始游戏」。若要自动化核对实际交付版，从标题一直营业到正式尾声再开店，运行

```powershell
& $g --path "$qa\project" --headless --fixed-fps 30 --quit-after 140000 res://tests/operating_route.tscn -- --route=B
```

检查 `IMMERSION_PASS B`、21 个收店夜、次日付费订单和完整日志。该场景继承 immersion，保留其独立零单路线，从第 3 天起按现有菜单补货，滚动到真实购买按钮，再通过订单、火候、取餐、交付和收款，逐笔核对现金和库存。正常速度录制此测试时用 `--max-fps 30`，去掉 `--headless --fixed-fps 30`。继承的接钥匙等检查以 30 帧每秒为采样口径。

旧版 `restaurant_smoke`、`pointer_shift`、`first_shift` 仍会调用旧场景，建议在后台单独验兼容。确认游戏画面时从主菜单新档进入，按[收官版本记录](Main-20261230.md)里的场景路径核对。

2026.12.30 补充。隔离目录跑 `res://tests/service_story.tscn` 检查上菜途中连点下一锅、切桌、暂停再恢复和预留校验。新档 `immersion --route=B` 与 `--ask`、`--trade` 的四种组合各跑一次。首夜汤面从订单到取餐要看按钮动词，首次普通单核对锅号和自动选中的收餐人。两次点错同菜目标都应保留托盘。另做一条每晚采购出餐的路线，核对正式尾声后仍能营业。旧版只测原流程，图形原速和固定步长结果分开记。

本轮使用 Windows、Godot `4.8.stable.steam.6b1d9928d`、GL Compatibility，编辑器及 4.8.stable 导出模板位于 Steam 安装目录。手动回归按下述顺序进行。[本轮结果](V3.2.1.md)和[作者反馈](Playtest-V3.2.1.md)分开归档。

地图衔接另跑 `res://tests/map_links.tscn`，核对带米、备货取消、南门返回、试演只读、条件下一幕、机位和核账回退。暂歇用 immersion 的 `--route=B`，分别追加 `--pause=stop`、`--pause=sublet`、`--pause=ask`、`--pause=short`，检查逐夜重谈。参数、场景组合与实测结果见[地图首轮记录](map-review/Report-1216.md)。未提交的测试需随运行依赖复制到隔离工程。

## 保护玩家数据

原目录为 `%APPDATA%\Godot\app_userdata\食堂经营 Demo`，Windows 试玩目录为 `%APPDATA%\Godot\app_userdata\Bar Story Playtest`。启动原工程前备份存档和设置到仓库外，核对文件名与 SHA-256。禁止在玩家目录创建测试槽、改名或替换旧档。正常情况下只读原件。不要把玩家文件写进日志、Git 或发行包。

以下 PowerShell 从项目根目录运行，创建一次性副本。先将要验收的源代码提交到本地，或把同一批源码复制到独立目录。不要在原工程创建测试用 override.cfg。示例中的测试槽由各测试实现，外层的独立用户目录同时隔离设置和旧档回退。

```powershell
$g = 'D:\steam\steamapps\common\Godot Engine\godot.windows.opt.tools.64.exe'
$id = 'BarStoryQA_' + [guid]::NewGuid().ToString('N')
$qa = Join-Path $env:TEMP $id
New-Item -ItemType Directory -Path $qa
git archive --format=zip -o "$qa\src.zip" HEAD
Expand-Archive -LiteralPath "$qa\src.zip" -DestinationPath "$qa\project"
$cfg = "[application]`nconfig/custom_user_dir_name=`"Godot/app_userdata/$id`"`n"
[IO.File]::WriteAllText("$qa\project\override.cfg", $cfg, [Text.UTF8Encoding]::new($false))
& $g --headless --path "$qa\project" --import 2>&1 | Tee-Object "$qa\import.log"
```

确认导入完成并无解析错误，再执行下列命令。Godot 的图形版程序在 PowerShell 中通过管道等待退出。默认按每秒 30 个固定仿真帧推进，30,000 帧仅为退出上限。验证结果时须同时查看退出码、成功标记和完整输出。

```powershell
function Invoke-BarStoryTest([string]$Name,[string]$Scene,[string[]]$Options=@()) {
    $frames = if ($Scene -in 'daytime_test','nighttime_test') {240} else {30000}
    & $g --headless --path "$qa\project" --fixed-fps 30 --quit-after $frames "res://tests/$Scene.tscn" -- @Options 2>&1 | Tee-Object "$qa\$Name.log"
    if ($LASTEXITCODE -ne 0) { throw "$Name failed" }
}
Invoke-BarStoryTest menu title_menu
Invoke-BarStoryTest streetZh street_ui
Invoke-BarStoryTest streetEn street_ui @('--en')
Invoke-BarStoryTest mainA saeki @('--route=A')
Invoke-BarStoryTest mainB saeki @('--route=B','--en')
Invoke-BarStoryTest mainC saeki @('--route=C')
Invoke-BarStoryTest linExpressions lin @('--expressions-only')
Invoke-BarStoryTest linRoute lin
Invoke-BarStoryTest jiangLibrary jiang @('--expressions-only')
Invoke-BarStoryTest jiangA jiang @('--route=A')
Invoke-BarStoryTest jiangB jiang @('--route=B','--en')
Invoke-BarStoryTest jiangC jiang @('--route=C')
Invoke-BarStoryTest taoLibrary tao @('--expressions-only')
Invoke-BarStoryTest taoA tao @('--route=A')
Invoke-BarStoryTest taoB tao @('--route=B','--en')
Invoke-BarStoryTest taoC tao @('--route=C')
Invoke-BarStoryTest shuichiLibrary shuichi @('--expressions-only')
Invoke-BarStoryTest shuichiA shuichi @('--route=A')
Invoke-BarStoryTest shuichiB shuichi @('--route=B','--en')
Invoke-BarStoryTest shuichiC shuichi @('--route=C')
Invoke-BarStoryTest dinersZh diners
Invoke-BarStoryTest dinersEn diners @('--en')
Invoke-BarStoryTest luwen luwen
Invoke-BarStoryTest luLibrary luwen_expressions @('--expressions-only')
Invoke-BarStoryTest luA luwen_expressions @('--route=A')
Invoke-BarStoryTest luB luwen_expressions @('--route=B','--en')
Invoke-BarStoryTest luC luwen_expressions @('--route=C')
foreach ($r in 'accept','refuse','decline','later','defer') {
    Invoke-BarStoryTest "ch-$r" chapter @("--route=$r",'--zh')
}
foreach ($s in 'chapter','counter_story','restaurant_smoke','pointer_shift','first_shift','daytime_test','nighttime_test') {
    Invoke-BarStoryTest $s $s
}
Invoke-BarStoryTest deliberate first_shift @('--deliberate')
foreach ($s in 'chapter','counter_story') {
    Invoke-BarStoryTest "$s-save" $s @('--zh','--slot=paired')
    Invoke-BarStoryTest "$s-resume" $s @('--zh','--slot=paired','--resume')
}
& $g --path "$qa\project" --audio-driver WASAPI --max-fps 60 res://tests/audio_check.tscn 2>&1 | Tee-Object "$qa\audio.log"
Select-String -Path "$qa\*.log" -Pattern 'SCRIPT ERROR|ERROR:|WARNING:|FAIL|_PASS'
```

|场景|复核内容|成功标记|
|---|---|---|
|saeki|三条同字母选择和盐量路线，独白、进门、交接、首夜、电脑、约见、再营业至周五。A 08:00 取消再等，B 11:05，C 10:50。检查回看只读。|`SAEKI_PASS`，仅 `TUESDAY_PASS` 不算通关|
|lin|[对白标记检查和试演](character-art/expressions.md)。专项检查发言、听者、缺省、重复和动作优先级。完整路线另查当前首夜演出与续玩|专项 `EXPRESSIONS_PASS`，完整路线还要有 `LIN_PASS` 及 `SAEKI_PASS`|
|jiang|[三种姿势、步态、收取伞和读档](character-art/jiang.md)。专项测 108 组、快速翻页和 30/60/120 Hz 过渡。完整路线按实际选择逐句核对，再从终端走到跨日换客与回看|专项 `JIANG_LIBRARY_PASS`，另查 240 次翻页和 120 Hz 检查。完整路线还要有 `JIANG_SCENE_PASS` 与 `SAEKI_PASS`|
|tao|[四种姿势、拖箱转身与交接](character-art/tao.md)。专项检查 144 组表演、180 个翻页时刻以及 30/60/120 Hz 的入座与起身。三条完整路线覆盖三种盐量、取餐盒、喝汤、续玩和跨日换客|专项查 `TAO_LIBRARY_PASS` 和最后的 120 Hz 检查。完整路线还要有 `TAO_SCENE_PASS` 与 `SAEKI_PASS`|
|shuichi|[佐伯的账本、低凳、擦布与转身](character-art/shuichi.md)。专项检查 144 组表演和 30/60/120 Hz 往返。完整路线覆盖交接、分支动作、九处专项续玩、终端和日常营业。图形采集可加 `--steps=已有目录`|专项查 `SHUICHI_LIBRARY_PASS` 及 120 Hz 往返。完整路线还要有 `SHUICHI_SCENE_PASS` 和 `SAEKI_PASS`|
|diners|[日常食客](character-art/diners.md) 的四套名单、三座位三帧率、低分、等待超时、空菜单、交餐、暂停和用餐中续玩。测试只用独立临时存档|中英文分别查 `DINERS_PASS`、12 条 `VISIT_PASS` 和完整日志。本轮 697 项/语言|
|luwen|[步态、持盘、出餐和住所](LuWen.md)，包括端着菜说话时不能被空手表情抢掉|`LUWEN_PASS`|
|luwen_expressions|两套衣服与左右朝向、说听不符、暂停和动作优先级。完整路线逐条核对本分支的提示，检查 382 续玩后持有芯片且恢复回避。见[图形采集命令](LuWen.md#复现与验收)|专项 `LUWEN_EXPRESSIONS_PASS`，完整路线还要有 `LUWEN_SCENE_PASS` 与 `SAEKI_PASS`|
|chapter|旧章接受、两种拒绝、暂缓、延期，跨进程保存与恢复|`CHAPTER_PASS`，分段先找 `CHAPTER_SAVE_PASS`|
|counter_story|旧横向吧台、兼容样本、错误存档及续玩|`COUNTER_PASS`、`BAR_RESTART_PASS`|
|restaurant_smoke|旧顶视营业三天及边界条件|`CANTEEN_SMOKE_PASS`|
|first_shift、pointer_shift|普通及慢节奏键盘回放、鼠标路径与送餐|`FIRST_SHIFT_PASS`、`POINTER_SHIFT_PASS`|
|daytime_test、nighttime_test|旧手工场景入口，限帧启动|无断言，不计通过数量|
|audio_check|真正的 WASAPI 混音，三段音乐、雨声、晴天、短音、静音和对白|不加 headless 或 fixed-fps，核对采样帧、峰值及 `MIX_PASS`|

兼容性另测时，每个副本只放一种存档，先确认数据目录已隔离。分别测试 `restaurant_progress.cfg`、`bar_story.cfg`、`bar_story_ch1.cfg`、`bar_story_v32.cfg`。点继续后检查场景路径、存档错误与原件哈希。旧 JSON 仅保护，不承诺迁移。回归含模拟输入、时钟调整和少量控件信号，不能代替作者体验。

## 图形模式

```powershell
New-Item -ItemType Directory -Path "$qa\shots-A"
& $g --path "$qa\project" --resolution 1152x648 --disable-vsync --fixed-fps 30 --quit-after 30000 res://tests/saeki.tscn -- --route=A "--capture=$qa\shots-A" 2>&1 | Tee-Object "$qa\gui-A.log"
```

B 使用独立截图目录、1280×720 与 `--route=B --en`。C 改用 `--fullscreen` 替换 resolution 参数，记录实际像素尺寸。依次看标题、黑屏独白、门口站位、交接和四检查、19:40 雨夜、三位顾客、选项、盐量和火候、取餐上菜、暂停续玩、收店与住所、电脑三页、街区、林澄进店和会面结果、三席订单、周五及回看。检查点击、键盘、文字边界、遮挡、异常黑屏与转场。

### 采集日常食客

在按上文准备好的隔离工程取图。每次指定新的输出目录，防止混入上次拍摄的片段。未指定 `--steps` 时不逐帧写盘。

```powershell
$take = Join-Path $qa ("diners-" + [guid]::NewGuid().ToString("N"))
New-Item -ItemType Directory -Path $take | Out-Null
& $g --path "$qa\project" --resolution 1152x648 --audio-driver Dummy --disable-vsync --fixed-fps 30 --quit-after 30000 res://tests/diners.tscn -- "--capture=$take" "--steps=$take\frames" 2>&1 | Tee-Object "$take\diners.log"
# 检查 DINERS_PASS 及 12 条 VISIT_PASS 后，可在仓库根目录重新拼排实录。
powershell.exe -NoProfile -ExecutionPolicy Bypass -File .\assets\aseprite\diners\preview-service.ps1 -Frames "$take\frames"
```

### 点餐与交付的前后层次

在隔离工程运行 `res://tests/service_story.tscn`，图形参数沿用上方的 `--capture`。检查 `SERVICE_STORY_PASS`。本轮增加提饭人等餐、托盘、交餐及交付前后读档，所有带饭盒的营业档均核对绘制顺序。比对 `runner-boxes`、`runner-resumed`、`runner-served`，再看 `fans-order-takeaway`、`pickup-fork-wait` 和 `boxes-packed`。客人遮住台面物件，托盘仍在手里，交付后不重复摆放。

## 交付门槛

1. 主线与兼容断言全部通过，失败或超时须查清。对照日志逐项处理错误和警告，不能仅凭退出码。变更数量要写明原因。
2. 抽查图形截图，确认中英界面和主要交互。混音测量与作者对音量的判断分别记录。
3. 按[构建步骤](Build.md)导出，在干净解压目录启动 EXE，核对日期与版本，进入黑屏独白。检查包中许可证、哈希、试玩数据目录与玩家原件。
4. 归档本地提交、结果、已知问题、截图和空白验收表。任何外发和推送都要单独授权。

## 第二轮阅读、终端与场景检查

沿用上方隔离工程、单独 user 目录和 Steam Godot 4.8。复制当前工作区的未跟踪脚本与数据，排除 .godot 缓存。用本地 override.cfg 指向新的 app_userdata 名称，检查后先 --headless --import。每个图形进程单独建截图目录，不要同时跑多个图形进程。下列命令只针对隔离副本 $qa，$g 沿用本页定义。

```powershell
$shots = Join-Path $qa 'reading'
New-Item -ItemType Directory -Force -Path $shots
& $g --path "$qa\project" --resolution 1152x648 --audio-driver Dummy --fixed-fps 30 --quit-after 60000 res://tests/reading.tscn -- "--capture=$shots"
& $g --path "$qa\project" --resolution 1152x648 --audio-driver Dummy --max-fps 60 res://tests/reading.tscn -- --live
& $g --path "$qa\project" --headless --audio-driver Dummy --fixed-fps 30 --quit-after 60000 res://tests/immersion.tscn -- --route=B --ask --trade
```

- reading 需要 READING_PASS，确认逐字补完、双击、H 恢复、L 不改分支、R 调节与配置读回、A 在选择和查物前停下、试演不存档。--live 需要 LIVE_PASS，用系统时钟测自动停留与转场，不能加 --fixed-fps。窗口另跑 1280x720、1920x1080，后者可在场景参数加 --fit-window 使用无边框精确尺寸。全屏用 --fullscreen 替代 --resolution。以日志 WINDOW 和实际 PNG 尺寸为准。
- immersion B 从新档先经营再续主线。依次测无附加参数、--ask、--trade、--ask --trade。暂歇单独用 --ask 加 --pause=stop、sublet、ask、short 中的一项。--route=C --trade 测赴约。--v1 和 --v2 分开跑，saeki 的 A/B/C 测更早的 tuesday。--line=263、272、408 分别检查汤碗、姓名与冷运箱恢复。--en 检查英文界面和周三前六场，后续主线保持中文。
- 对照[实机图](ui-review/index.html)检查首单人物、选择上下文、终端遮罩、到账与库存状态、底层点击、关闭焦点。roof 图形模式同时验证票据、选项和两条分支的无 UI 像素。测试以退出码 0、有对应 PASS、无脚本错误为准。roof_walk 是手动场景，单独打开到帧上限不能算通过。
- 结果与局限看[第二轮报告](Story-Polish.md)。测试只在独立目录写临时存档。自动操作、定位截帧与作者亲自试玩分别记录。

## 住所私信二稿

沿用上文独立目录，以下每行是一组参数。使用同一份最新源码，含未提交的新文件。进程重启三步必须同一个独立用户目录，测试槽已存在时改用新的目录。先测修一、江岚与首周五，再测扩展分支。

~~~powershell
$common = @('--path', "$qa\project", '--headless', '--audio-driver', 'Dummy', '--fixed-fps', '30', '--quit-after', '140000')
& $g @common res://tests/terminal_language.tscn
& $g @common res://tests/en_review.tscn -- --en
& $g @common res://tests/reading.tscn -- --en
& $g @common res://tests/mainline.tscn -- --en
& $g @common res://tests/private_mail.tscn -- --en
& $g @common res://tests/private_mail.tscn -- --en --more
& $g @common res://tests/terminal.tscn -- --en
& $g @common res://tests/mail_route.tscn -- --route=B --en
& $g @common res://tests/mail_route.tscn -- --route=B --trade --other --en
& $g @common res://tests/private_mail.tscn
& $g @common res://tests/private_mail.tscn -- --receive
& $g @common res://tests/private_mail.tscn -- --read
& $g @common res://tests/private_mail.tscn -- --sent
& $g @common res://tests/private_mail.tscn -- --more
& $g @common res://tests/mail_route.tscn -- --route=B
& $g @common res://tests/mail_route.tscn -- --route=B --trade --other
& $g @common res://tests/continuity.tscn
~~~

- private_mail 查 MAIL_PASS 和 FRIDAY 原句。--more 用定点存档验证每个选项、追发、延迟、忙碌、身份、历史、提醒和旧档。七人同时来信仅用于版面检查。收件日不能由该布局推定。另核 --receive、--read、--sent 三次启动的收件、已读后实发、重开不追发。
- en_review 查 EN_REVIEW_PASS。核对读号和归还、迟到、收店回想、两位徒弟的查物与备餐状态。用 1152×648 和 1360×765 复查换行，切回中文后应保持原有分支。reading 和 mainline 再各跑一次不带 --en 的中文路线。
- terminal_language 查 TERMINAL_LANGUAGE_PASS。用同一隔离档从中文切英文回复梅姐，切回中文核对记录。检查 messages 和 evenings 的译文、可见气泡和按钮宽度。联系人集中投递只用于排版，实际许可、时限、周五回话按 mail_route 和 private_mail 复验。用英文运行同样要检查日志和截图。
- immersion 当前 A、C 路线在未补货的周五核对无新单时的还款句。有餐、无餐、未实发、实际回复各分支另跑 private_mail。回访显示的文字与当前语言匹配，存档仍核原句。
- mail_route 从标题实际游玩。查 MAIL NIGHT、MAIL ROUTE、IMMERSION_PASS 和日志全文。分别经过 call 与 own，检查两种回复、还款、发送后落盘、整条路线和尾声再开店。普通 immersion 四结局和 operating_route 仍需另跑。
- 图形检查将 --headless 换为 --windowed --resolution 1152x648、1280x720 或 --fullscreen。场景后的 -- 之后加 --capture=独立空目录，可加 --en。检查 DISPLAY 的真实尺寸和模式、中文长句、旧消息回看、焦点和提示。切换语言后核对私信正文、回复和历史。存档应保留中文原句与选择。仅固定帧自动化不能代表手感、原速节奏和作者认可。
- 对照[当前条件](终端闲聊工作语料/README.md)。旧终端测试继续执行下列场景，含 evenings 默认和 --other。旧档还款当班仅说还款，照片回应在下次见面核对。

## 第三轮人物与终端（旧档）

在上面建好的独立工程、独立 user 目录内运行。每组图另建一个空目录。先做导入，实时时段不要加 --fixed-fps。

~~~powershell
& $g --path "$qa\project" --headless --audio-driver Dummy --fixed-fps 30 res://tests/terminal.tscn
& $g --path "$qa\project" --headless --audio-driver Dummy --fixed-fps 30 res://tests/evenings.tscn -- --route=B --nochat
& $g --path "$qa\project" --headless --audio-driver Dummy --fixed-fps 30 res://tests/evenings.tscn -- --route=B --trade --late
& $g --path "$qa\project" --resolution 1152x648 --audio-driver Dummy --max-fps 30 res://tests/evenings.tscn -- --route=B --live --capture="$qa\live"
~~~

- terminal 用针对性布景和真实存读测关机、重进、跳读、旧档和保密。图形模式加 --capture 和可选 --en。查 TERMINAL_PASS。要验进程重启，在同一隔离工程先以 --first 启动，再以 --resume 启动，查 RESTART_SAVED 和 RESTART_PASS。
- evenings 继承 immersion。默认每晚读完并选第一项。--other 改第二项，--ask 与 --trade 组合可达四个结尾。--nochat 不读，--skip 正常阅读但周四周五提前收店，--late 到第九天才打开。查 IMMERSION_PASS、READ 与末尾全日志。--live 原速从新档到回店，再切换免存的周日报价片段，查 LIVE_PASS 和试演前后存档相同。
- 复核[实机界面](third/index.html)与[分支清单](third/Tests.md)。只在日志无错误、退出成功且有正确终点时计入。
