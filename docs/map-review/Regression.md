# 隔离工程末轮回归

Godot 4.8.stable.steam.6b1d9928d · Windows · 2026-12-27 · [审查报告](Report-1216.md)

以下为最后一次导入后的独立进程结果。脚本执行速度不等于游玩时长。每个用例有自己的用户目录。图形组使用 GL Compatibility、1152 × 648 和截图输出。全部传入 --audio-driver Dummy 与 --fixed-fps 30。日志核对了返回码、通过标记、ERROR、WARNING 及失败标记。参数栏省略仅用于截图的 --capture。

| 场景 tests/*.tscn | 附加参数 | 渲染 | 退出码 | 错误或警告 | 日志通过标记 |
|---|---|---|---:|---:|---|
| map_links | 默认 | 图形 | 0 | 0 | `MAP_LINKS_PASS 53` |
| mainline | 默认 | 图形 | 0 | 0 | `MAINLINE_PASS 101 scenes / 70 assertions` |
| district | 默认 | 图形 | 0 | 0 | `DISTRICT_PASS 58 zh` |
| district | --en | 图形 | 0 | 0 | `DISTRICT_PASS 58 en` |
| story_resume | 默认 | 无窗口 | 0 | 0 | `STORY_RESUME_PASS 44` |
| service_story | 默认 | 图形 | 0 | 0 | `SERVICE_STORY_PASS 325` |
| continuity | 默认 | 图形 | 0 | 0 | `CONTINUITY_PASS 101 scenes / 795 lines including variants` |
| market_map | 默认 | 图形 | 0 | 0 | `MARKET_MAP_PASS 39 zh` |
| immersion | --route=A | 图形 | 0 | 0 | `IMMERSION_PASS A 342` |
| immersion | --route=C --trade | 图形 | 0 | 0 | `IMMERSION_PASS C 341` |
| immersion | --route=B | 图形 | 0 | 0 | `IMMERSION_PASS B nights 21 自己的名字 480` |
| immersion | --route=B --ask | 无窗口 | 0 | 0 | `IMMERSION_PASS B nights 21 灯火依旧 484` |
| immersion | --route=B --trade | 无窗口 | 0 | 0 | `IMMERSION_PASS B nights 17 没有招牌的交易所 452` |
| immersion | --route=B --ask --trade | 无窗口 | 0 | 0 | `IMMERSION_PASS B nights 20 最后一晚 473` |
| title_menu | 默认 | 无窗口 | 0 | 0 | `TITLE_MENU_PASS 25` |
| counter_story | --zh | 无窗口 | 0 | 0 | `COUNTER_PASS 62   day=2 wallet=86 sales=59 map=underground` |
| saeki | --route=A | 无窗口 | 0 | 0 | `SAEKI_PASS A 202` |
| saeki | --route=B --en | 无窗口 | 0 | 0 | `SAEKI_PASS B 200` |
| saeki | --route=C | 无窗口 | 0 | 0 | `SAEKI_PASS C 202` |
| street_ui | --en | 无窗口 | 0 | 0 | `STREET_UI_PASS 26 en` |
| entrance | 默认 | 图形 | 0 | 0 | `ENTRANCE_PASS 200 checks` |
| cinema | 默认 | 图形 | 0 | 0 | `CINEMA_PASS 110 checks` |
| bridge | 默认 | 图形 | 0 | 0 | `BRIDGE_PASS 36 checks` |
| station | 默认 | 图形 | 0 | 0 | `STATION_PASS 35 checks` |
| depot | 默认 | 图形 | 0 | 0 | `DEPOT_PASS 116 checks` |
| residence | 默认 | 图形 | 0 | 0 | `RESIDENCE_PASS 62 checks` |
| roof | 默认 | 图形 | 0 | 0 | `ROOF_PASS 129 checks` |
| flat | 默认 | 图形 | 0 | 0 | `FLAT_PASS 31 checks` |
| ladder | 默认 | 图形 | 0 | 0 | `LADDER_PASS 84 checks` |
| drydock | 默认 | 无窗口 | 0 | 0 | `DRYDOCK_PASS 3 checks` |
| verification | 默认 | 无窗口 | 0 | 0 | `VERIFICATION_PASS 8 checks` |
| annex | 默认 | 图形 | 0 | 0 | `ANNEX_PASS 42 checks` |
| upstairs | 默认 | 图形 | 0 | 0 | `UPSTAIRS_PASS 41 checks` |
| office | 默认 | 图形 | 0 | 0 | `OFFICE_PASS 131 checks` |
| dining | 默认 | 图形 | 0 | 0 | `DINING_PASS 86 checks` |
| east | 默认 | 图形 | 0 | 0 | `EAST_PASS 108 checks` |
| east_tail | 默认 | 图形 | 0 | 0 | `EAST_TAIL_PASS 35 checks` |
| immersion | --route=B --v1 | 无窗口 | 0 | 0 | `IMMERSION_PASS B nights 21 自己的名字 303` |
| immersion | --route=C --v2 | 无窗口 | 0 | 0 | `IMMERSION_PASS C 385` |
| immersion | --route=C | 无窗口 | 0 | 0 | `IMMERSION_PASS C 349` |
| immersion | --route=B --en | 无窗口 | 0 | 0 | `IMMERSION_PASS B nights 21 自己的名字 480` |

## 暂歇与跨夜重谈补测

在第二份隔离副本加严路线断言。前四次验证实际经过指定分支、未交号、暂歇关灯、下次从周日重谈、再次进入正式结局。后四次重跑原有正常营业路线。两批合计 49 次，29 次图形。

| 场景 tests/*.tscn | 附加参数 | 渲染 | 退出码 | 错误或警告 | 日志通过标记 |
|---|---|---|---:|---:|---|
| immersion | --route=B --pause=stop | 图形 | 0 | 0 | `IMMERSION_PASS B nights 21 灯火依旧 487` |
| immersion | --route=B --pause=sublet | 图形 | 0 | 0 | `IMMERSION_PASS B nights 21 灯火依旧 487` |
| immersion | --route=B --pause=ask | 图形 | 0 | 0 | `IMMERSION_PASS B nights 21 灯火依旧 487` |
| immersion | --route=B --pause=short | 图形 | 0 | 0 | `IMMERSION_PASS B nights 21 灯火依旧 487` |
| immersion | --route=B | 无窗口 | 0 | 0 | `IMMERSION_PASS B nights 21 自己的名字 480` |
| immersion | --route=B --ask | 无窗口 | 0 | 0 | `IMMERSION_PASS B nights 21 灯火依旧 484` |
| immersion | --route=B --trade | 无窗口 | 0 | 0 | `IMMERSION_PASS B nights 17 没有招牌的交易所 452` |
| immersion | --route=B --ask --trade | 无窗口 | 0 | 0 | `IMMERSION_PASS B nights 20 最后一晚 473` |

## 外带饭盒遮挡与交付补测

在旧实现上，新增的台面顺序断言按预期失败。复现时先后见到两个相邻客人的脸被盒子盖住。修复后以最终台面位置复测下表 9 次，含 4 次图形。三批验收合计 58 次，33 次图形。试摆与故障复现另计。

service_story 从 325 项增到 377 项。补提饭人到店、取菜、交餐前后两次恢复，并对带饭盒的每次新入场和读档检查台面在角色身后。另核对[外带饭盒](index.html#31)、[球迷取餐](index.html#32)、[恢复](index.html#33)、[交付](index.html#34)、[压钱分支](index.html#35)和[第三盒](after/boxes-packed.png)。

| 场景 tests/*.tscn | 附加参数 | 渲染 | 退出码 | 错误或警告 | 日志通过标记 |
|---|---|---|---:|---:|---|
| service_story | 默认 | 图形 | 0 | 0 | `SERVICE_STORY_PASS 377` |
| service_story | 默认 | 无窗口 | 0 | 0 | `SERVICE_STORY_PASS 377` |
| dining | 默认 | 图形 | 0 | 0 | `DINING_PASS 86 checks` |
| continuity | 默认 | 图形 | 0 | 0 | `CONTINUITY_PASS 101 scenes / 795 lines including variants` |
| mainline | 默认 | 图形 | 0 | 0 | `MAINLINE_PASS 101 scenes / 70 assertions` |
| immersion | --route=B | 无窗口 | 0 | 0 | `IMMERSION_PASS B nights 21 自己的名字 480` |
| immersion | --route=B --ask | 无窗口 | 0 | 0 | `IMMERSION_PASS B nights 21 灯火依旧 484` |
| immersion | --route=B --trade | 无窗口 | 0 | 0 | `IMMERSION_PASS B nights 17 没有招牌的交易所 452` |
| immersion | --route=B --ask --trade | 无窗口 | 0 | 0 | `IMMERSION_PASS B nights 20 最后一晚 473` |
