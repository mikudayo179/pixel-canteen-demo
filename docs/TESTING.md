# 试玩构建的验证方法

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
|diners|[日常食客](character-art/diners.md) 的四套名单、三座位三帧率、低分、等待超时、空菜单、交餐、暂停和用餐中续玩。测试只用独立临时存档|中英文分别查 `DINERS_PASS`、12 条 `VISIT_PASS` 和完整日志。当前每轮 427 项|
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
powershell.exe -NoProfile -ExecutionPolicy Bypass -File .\tools\aseprite\diners\preview-service.ps1 -Frames "$take\frames"
```

### 点餐与交付的前后层次

在隔离工程运行 `res://tests/service_story.tscn`，图形参数沿用上方的 `--capture`。检查 `SERVICE_STORY_PASS`。本轮增加提饭人等餐、托盘、交餐及交付前后读档，所有带饭盒的营业档均核对绘制顺序。比对 `runner-boxes`、`runner-resumed`、`runner-served`，再看 `fans-order-takeaway`、`pickup-fork-wait` 和 `boxes-packed`。客人遮住台面物件，托盘仍在手里，交付后不重复摆放。

## 交付门槛

1. 主线与兼容断言全部通过，失败或超时须查清。对照日志逐项处理错误和警告，不能仅凭退出码。变更数量要写明原因。
2. 抽查图形截图，确认中英界面和主要交互。混音测量与作者对音量的判断分别记录。
3. 按[构建步骤](Build.md)导出，在干净解压目录启动 EXE，核对日期与版本，进入黑屏独白。检查包中许可证、哈希、试玩数据目录与玩家原件。
4. 归档本地提交、结果、已知问题、截图和空白验收表。任何外发和推送都要单独授权。
