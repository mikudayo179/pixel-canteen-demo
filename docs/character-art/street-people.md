# 地下市场摊主与街坊

2026-12-24 · V1 · 基线 `66b0062` · [角色档案](README.md) · [剧情人物缺口](roster.md)

![左为摊主招呼、递货，右为街坊招手、交谈、接米](../street-people/exchange.gif)

取自第二天的两个实际场景。左侧进场和递货之间延长了待机停留，以便并排比较。人物按游戏原速播放，局部最近邻放大 4 倍。

| 角色 | 本轮采用的候选外形 | 源稿与单独预览 |
|---|---|---|
| 地下市场摊主 · `seller` | 宽肩、鬓角花白、浅色头带扎在一侧。酒红袖口卷起，青绿围裙。左手招呼，双手将扎好的纸包推到台沿 | [可编辑源稿](../../assets/aseprite/seller/street.aseprite) · [图集](../../assets/characters/seller/street.png) · [待机](../seller/street-idle_down.gif) · [招呼](../seller/street-greet_down.gif) · [递货](../seller/street-pack_down.gif) |
| 街坊 · `neighbor` | 沿用青帽与橘红外套，增加帽上的小铜扣、浅围巾和斜挎袋。右手招呼，接米时两手收拢、点头 | [可编辑源稿](../../assets/aseprite/neighbor/street.aseprite) · [图集](../../assets/characters/neighbor/street.png) · [待机](../neighbor/street-idle_down.gif) · [招手](../neighbor/street-wave_down.gif) · [交谈](../neighbor/street-talk_down.gif) · [接米](../neighbor/street-receive_down.gif) |

## 动作接入

作者建议轻量俯视。对照[陆闻俯视](../luwen/street-4.png)、[街区](../../counter/street.gd)、[摊位](../../restaurant/market.tscn)及[世界配置](../../assets/maps/world.json)，两人都在固定位置。街坊画全身，摊主画到台沿。单向 20×20 透明格、2 倍显示，比陆闻的 16×20 多出的横向空间用于手势。未新增姓名、背景、剧情、侧视、行走或食客动作。外形细节待作者体验。

- **摊主**共 17 帧，待机 4、点头抬手 7、递货 6。保留原 `Market/Seller` 碰撞。进场转暗时先站稳，亮起后再举手。购买成功发出 `purchased`，同次购物多件合成一次递货，切背包后也等最后一个面板关闭。只浏览不出包，离场清除未播动作。
- **街坊**共 20 帧，待机 4、招手 6、说话 4、接米 6。委托未接时靠近才招呼，走远后才允许再次招呼。交谈不打断举到一半的手。接米仅由 `GameState.respond` 成功后的完成分支触发。原有叹号、任务条件、扣米、奖励和保存时机保留。
- **共同部分**由 [street_actor.gd](../../restaurant/street_actor.gd) 调用 [PixelTrack](../../restaurant/pixel_track.gd)，锚点为 (10,11)，支撑线为第 18 行（从 0 起算），分别对准台沿与脚底。人物隐藏时清除临时姿势。原生分层保留临时物件、眼睛、手臂和手掌，支撑线、眨眼、图层可见性及道具标签由现有工具检查。

## 实机验收

| 证据 | 结果 |
|---|---|
| [街区原尺寸](../street-people/street-idle.png) · [靠近](../street-people/street-wave.png) · [委托](../street-people/street-offer.png) | 鼠标寻路、招手衔接、取消、按 E 重进、接受与拒绝均通过 |
| [摊主招手](../street-people/market-greet.png) · [递货](../street-people/market-parcel.png) · [接米](../street-people/street-rice.png) | 空手离开、缺米、两次购买、切背包、关窗、交付、重复交付和重新读档均通过。提示避开摊位和食材名 |
| Aseprite 1.3.18.7 | 摊主源稿 9 层、街坊源稿 10 层，合计 37 帧、7 个标签。重新打开、重复导出、逐像素对照、透明边距、帧差、瞳孔可见和临时道具校验通过 |
| Godot 4.8 Steam，隔离工程与独立用户目录 | [专项](../../tests/street_people.gd)中文图形、英文无头各 25 项。原流程 `counter_story` 62、`restaurant_smoke` 142、`luwen` 73、`pointer_shift` 81 项。首夜 A/B/C 分别 167、165、166 项。日常营业中英文各 427 项，均通过 |

## 复用

在项目根目录用 PowerShell 运行，普通重导保留源稿手修。需要从 Lua 重建时先备份源稿，再使用 [工具说明](../../assets/aseprite/README.md)里的 `-RebuildSource`。

```powershell
foreach ($id in 'seller','neighbor') {
    powershell.exe -NoProfile -ExecutionPolicy Bypass -File .\assets\aseprite\export.ps1 -Character $id
    if ($LASTEXITCODE) { throw "Export failed for $id" }
}
```

按[隔离测试说明](../TESTING.md)创建测试用的 `$qa\project` 和 `$g`，从仓库根目录采集。每次使用新的帧目录，合成预览需要本机 FFmpeg。

```powershell
$take = Join-Path $qa ('people-' + [guid]::NewGuid().ToString('N'))
New-Item -ItemType Directory -Path $take | Out-Null
& $g --path "$qa\project" --resolution 1152x648 --audio-driver Dummy --disable-vsync --fixed-fps 30 --quit-after 30000 res://tests/street_people.tscn -- "--capture=$take" "--steps=$take\frames" 2>&1 | Tee-Object "$take\street.log"
if ($LASTEXITCODE -or !(Select-String -LiteralPath "$take\street.log" -SimpleMatch -Pattern 'STREET_PEOPLE_PASS')) { throw 'Street test failed' }
powershell.exe -NoProfile -ExecutionPolicy Bypass -File .\assets\aseprite\street\preview.ps1 -Frames "$take\frames"
```

图形测试的截图和帧序列保存在本次采集目录。合成脚本更新本页 GIF。更新整屏证据时先复核采集目录下的 PNG。
