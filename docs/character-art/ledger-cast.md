# 验件、收条与价目表

2026-12-27 · [五人对照](../ledger-cast/lineup.png) · [逐帧试演](../ledger-cast/preview.html) · [角色清单](roster.md) · [制作速查](start.md)

本次按[实装主线](../../assets/story/mainline.json)的在场人物接入，沿用四个现有场次和支线条件。每人一份 80×92 侧视分层稿。下表中的发型、衣着、体型、配色和道具细节是本轮美术选择，尚待作者看图确认。剧本、营业名单、价格和存档格式保持原样。

| 角色与可编辑源稿 | 帧 / 动画 | 客人看到的动作 | 实机画面 |
|---|---:|---|---|
| [蓝衣验件员](../../assets/aseprite/reader_clerk/side.aseprite) | 211 / 28 | 蓝制服、额前翘发、黄线胸袋。一手提箱，另一手将读头收进胸袋。后一句换成提饭盒的球迷 | [窗桌](../ledger-cast/reader.png) · [收读头](../ledger-cast/reader.gif) |
| [旧经手人](../../assets/aseprite/bookkeeper/side.aseprite) | 255 / 32 | 退发际、全框镜、赭色背心。先招手，指着收条让陆闻翻面，认签字时把眼镜拿下来 | [招手](../ledger-cast/beckon.png) · [翻面提示](../ledger-cast/turn.gif) · [摘镜](../ledger-cast/sign.gif) |
| [另一位申请人](../../assets/aseprite/claimant/side.aseprite) | 208 / 28 | 短发、铜发夹、绿短衣和砖红围巾。等候时反复捏照片的边，退件后换拿收条 | [合照与签名](../ledger-cast/sign.png) · [退件](../ledger-cast/return.gif) · [举收条](../ledger-cast/claim.gif) |
| [退垫款的来客](../../assets/aseprite/advance_guest/side.aseprite) | 267 / 32 | 低发髻、紫红便服、袖口的小珠子。拿出凭据，坐稳问利钱，听陆闻划界限，用筷子蘸水写、划、补 | [凭据](../ledger-cast/voucher.gif) · [落座](../ledger-cast/interest.gif) · [倾听](../ledger-cast/boundary.gif) · [水迹](../ledger-cast/water.gif) |
| [送餐员](../../assets/aseprite/courier/side.aseprite) | 207 / 28 | 短檐头盔、橙色防雨衣、墨绿保温袋。停步时袋子晃回身侧，问话时指两把锅铲，另一手仍提着袋子 | [停下](../ledger-cast/brake.gif) · [锅铲](../ledger-cast/pans.png) · [问话](../ledger-cast/pans.gif) |

## 复用和画面边界

- `uniform` 借店时魏师傅在窗桌，验件员取代原来的空制服。三名路人仅在窗外显示暗色剪影。熟客敲门时一并撤掉。
- `after_c` 全景借用原货栈的桌前遮挡。收条特写用两侧空位放人物，[第 14、15 日](../ledger-cast/turn.png)都可读。[两张收条合圈](../ledger-cast/joined.png)时切走人物。回退和读档仍按原货栈翻面进度。
- `after_b` 的杯口和筷尖使用同一坐标。划掉、补写各有一次停顿。松手时筷子靠回杯沿，回退和续读保留最后的水迹。
- `talk` 送餐员离开后撤掉保温袋和锅铲。[老客指价目表](../ledger-cast/price.gif)沿用敞领口同伴和分饺子时的伸手动作，菜单翻面照旧。
- [终端混合发言截图](../ledger-cast/jiang-messages.png)和[陶叔的对话](../ledger-cast/tao-messages.png)按每行发言人核对。原因和防复发检查见[案例 28](cases.md)。

## 验收与复现

Aseprite 检查五份分层源稿，共 1,148 帧、148 段。四组说话和四组倾听各有站坐姿势，每人另有三段专属动作。两次普通导出的源稿、图集、运行时配置、对照图与试演页数据共 17 项校验值一致。浏览器实测 5 人、104 个动作按钮、144 段独立动作与 17 段实录。两位试餐者各有夹菜、喝汤两段动作需要场景中的餐具，这四段随游戏合成。试演页支持半速、逐帧和重播。

[Godot 专项](../../tests/ledger_cast.gd)使用独立存档。中文和英文换菜各通过 536 项。旧经手人和退垫款的来客仅在验收时临时安排[烤鱼](../ledger-cast/bookkeeper-meal.gif)和[汤面](../ledger-cast/advance_guest-meal.gif)，再互换成[旧经手人喝汤](../ledger-cast/bookkeeper-soup.gif)和[来客吃鱼](../ledger-cast/advance_guest-fish.gif)。另三位按访客处理。共用的[检查方法](../../tests/actor_checks.gd)覆盖站坐表情、步态、点餐、评价、离店和续读。[连续性](../../tests/continuity.gd)核对 101 场、795 个含条件分支的对白位置。

在[隔离工程](../TESTING.md)运行。导出和录制使用[现有批处理](../../assets/aseprite/README.md#验件收条与价目表)，实机录制用全新的空目录。

```powershell
python tools/character_brief.py --check
python assets/aseprite/actor_card.py --check reader_clerk bookkeeper claimant advance_guest courier
powershell.exe -NoProfile -ExecutionPolicy Bypass -File assets/aseprite/export-story-cast.ps1 -Ledger
godot --headless --path . --fixed-fps 30 res://tests/ledger_cast.tscn
godot --headless --path . --fixed-fps 30 res://tests/ledger_cast.tscn -- --en --swap
godot --headless --path . --fixed-fps 30 res://tests/continuity.tscn
godot --headless --path . --fixed-fps 30 res://tests/immersion.tscn -- --route=B
```
