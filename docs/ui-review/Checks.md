# 第二轮运行回执

[集中报告](../Story-Polish.md) · [截图对比](index.html) · [复测步骤](../TESTING.md)

2026-12-28 · Windows · Godot 4.8.stable.steam.6b1d9928d · GL Compatibility · NVIDIA GeForce RTX 4080 SUPER。以下只收每个组合最后一次有通过标志的运行，按场景名排序。重复路线不累计成独立断言。检查过程里的失败与修复见集中报告。

无窗口及图形回归通常使用 --fixed-fps 30、Dummy 音频和隔离用户目录。live 一项用系统时钟，单独限帧 60。图形列按实际截图尺寸记录。窗口装饰可能令请求的 1080 高度缩短，只有 reading 加 --fit-window 处理了这种限制。--fullscreen 为真正全屏。

|场景|场景选项|运行与实际画幅|最后通过标志|
|---|---|---|---|
|annex|默认|无窗口|ANNEX_PASS 28 checks|
|bridge|默认|无窗口|BRIDGE_PASS 9 checks|
|chapter|默认|无窗口|CHAPTER_PASS accept 64 checks, day 2|
|chapter_cast|默认|无窗口|CHAPTER_CAST_PASS 586 checks|
|cinema|默认|无窗口|CINEMA_PASS 44 checks|
|continuity|默认|无窗口|CONTINUITY_PASS 101 scenes / 795 lines including variants|
|counter_story|默认|窗口 1152 × 648|COUNTER_PASS 62   day=2 wallet=86 sales=59 map=underground|
|counter_story|默认|无窗口|COUNTER_PASS 62   day=2 wallet=86 sales=59 map=underground|
|depot|默认|无窗口|DEPOT_PASS 41 checks|
|diners|--en|无窗口|DINERS_PASS 697 checks|
|diners|默认|无窗口|DINERS_PASS 697 checks|
|dining|默认|无窗口|DINING_PASS 61 checks|
|district|--en|无窗口|DISTRICT_PASS 38 en|
|district|默认|无窗口|DISTRICT_PASS 38 zh|
|drydock|默认|无窗口|DRYDOCK_PASS 3 checks|
|east|默认|无窗口|EAST_PASS 35 checks|
|east_tail|默认|无窗口|EAST_TAIL_PASS 22 checks|
|entrance|默认|无窗口|ENTRANCE_PASS 133 checks|
|first_shift|默认|无窗口|FIRST_SHIFT_PASS|
|flashbacks|默认|无窗口|FLASHBACKS_PASS 1332 checks|
|flat|默认|无窗口|FLAT_PASS 18 checks|
|immersion|--A|无窗口|IMMERSION_PASS A 349|
|immersion|--route=B --ask --pause=ask|无窗口|IMMERSION_PASS B nights 21 灯火依旧 494|
|immersion|--route=B --ask --pause=short|无窗口|IMMERSION_PASS B nights 21 灯火依旧 494|
|immersion|--route=B --ask --pause=stop|无窗口|IMMERSION_PASS B nights 21 灯火依旧 494|
|immersion|--route=B --ask --pause=sublet|无窗口|IMMERSION_PASS B nights 21 灯火依旧 494|
|immersion|--route=B --ask --trade|无窗口|IMMERSION_PASS B nights 20 最后一晚 480|
|immersion|--route=B --ask|无窗口|IMMERSION_PASS B nights 21 灯火依旧 491|
|immersion|--route=B --en|无窗口|IMMERSION_PASS B nights 21 自己的名字 487|
|immersion|--route=B --ask --trade|窗口 1886 × 1061|IMMERSION_PASS B nights 20 最后一晚 480|
|immersion|--route=B --ask|窗口 1280 × 720|IMMERSION_PASS B nights 21 灯火依旧 491|
|immersion|--route=B --en|窗口 1152 × 648|IMMERSION_PASS B nights 21 自己的名字 487|
|immersion|--route=B|窗口 1152 × 648|IMMERSION_PASS B nights 21 自己的名字 487|
|immersion|--route=B --line=263|无窗口|SUPPER_PASS 263 B 290|
|immersion|--route=B --line=272|无窗口|SUPPER_PASS 272 B 290|
|immersion|--route=B --line=408|无窗口|SUPPER_PASS 408 B 290|
|immersion|--route=B --trade|无窗口|IMMERSION_PASS B nights 17 没有招牌的交易所 459|
|immersion|--route=B --v1|无窗口|IMMERSION_PASS B nights 21 自己的名字 310|
|immersion|--route=B --v2|无窗口|IMMERSION_PASS B nights 21 自己的名字 520|
|immersion|--route=B|无窗口|IMMERSION_PASS B nights 21 自己的名字 487|
|immersion|--route=C --trade|无窗口|IMMERSION_PASS C 348|
|immersion|--route=C|无窗口|IMMERSION_PASS C 356|
|jiang|--route=B|无窗口|SAEKI_PASS B 780|
|ladder|默认|无窗口|LADDER_PASS 15 checks|
|ledger_cast|默认|无窗口|LEDGER_CAST_PASS 581 checks|
|lin|--route=B|无窗口|SAEKI_PASS B 328|
|mainline|默认|无窗口|MAINLINE_PASS 101 scenes / 70 assertions|
|map_links|默认|无窗口|MAP_LINKS_PASS 53|
|office|默认|无窗口|OFFICE_PASS 47 checks|
|pointer_shift|默认|无窗口|POINTER_SHIFT_PASS 81|
|reading|--en --fit-window|窗口 1920 × 1080|READING_PASS 29|
|reading|--en|窗口 1886 × 1061|READING_PASS 29|
|reading|默认|窗口 1280 × 720|READING_PASS 29|
|reading|默认|全屏 1920 × 1080|READING_PASS 29|
|reading|--live|窗口 实速计时|LIVE_PASS 5  short=1766ms  long=5873ms|
|reading|默认|窗口 1152 × 648|READING_PASS 29|
|reading|默认|无窗口|READING_PASS 29|
|residence|默认|无窗口|RESIDENCE_PASS 37 checks|
|restaurant_smoke|默认|无窗口|CANTEEN_SMOKE_PASS: 142 assertions; 3 complete shifts.|
|roof|默认|窗口 1152 × 648|ROOF_PASS 135 checks|
|roof|默认|无窗口|ROOF_PASS 83 checks|
|saeki|--route=B --en|无窗口|SAEKI_PASS B 204|
|saeki|--route=B|窗口 1152 × 648|SAEKI_PASS B 204|
|saeki|--route=B|无窗口|SAEKI_PASS B 204|
|saeki|--route=C|无窗口|SAEKI_PASS C 206|
|saeki|默认|无窗口|SAEKI_PASS A 206|
|service_story|默认|窗口 1152 × 648|SERVICE_STORY_PASS 452|
|service_story|默认|无窗口|SERVICE_STORY_PASS 452|
|shuichi|--route=B|无窗口|SAEKI_PASS B 882|
|station|默认|无窗口|STATION_PASS 14 checks|
|story_cast|默认|无窗口|STORY_CAST_PASS 2140 checks|
|story_resume|默认|无窗口|STORY_RESUME_PASS 44|
|street_ui|--en|窗口 1152 × 648|STREET_UI_PASS 26 en|
|street_ui|默认|窗口 1152 × 648|STREET_UI_PASS 26 zh|
|street_ui|默认|无窗口|STREET_UI_PASS 26 zh|
|supper_cast|默认|无窗口|SUPPER_CAST_PASS 632 checks|
|tao|--route=B|无窗口|SAEKI_PASS B 961|
|title_menu|默认|窗口 1152 × 648|TITLE_MENU_PASS 28|
|title_menu|默认|无窗口|TITLE_MENU_PASS 28|
|trio|默认|无窗口|TRIO_PASS 500 checks|
|upstairs|默认|无窗口|UPSTAIRS_PASS 31 checks|
|verification|默认|无窗口|VERIFICATION_PASS 8 checks|
|window_cast|默认|无窗口|WINDOW_CAST_PASS 587 checks|

共 45 个测试场景，83 个运行组合，其中图形 17 个。另有一次无错误的资源导入。roof_walk 单独启动是手动场景，不计入通过数。屋顶往返另由 roof 自动检查。

修复后的记录包括图形 roof 像素检查。基线图来自修改前同一工作区的副本。自动测试中用的长数字行号会被实际分场长度钳制到最后一句，不表示该场有 99 句。
