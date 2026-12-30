# 东口、窗桌、旧港与影院

[五人对照](../window-cast/lineup.png) · [逐帧试演与实机动画](../window-cast/preview.html) · [专项检查](../../tests/window_cast.gd) · [身份清单](roster.md)

五人各有独立的 80×92 侧视全身稿，合计 1,006 帧、137 段。每人四组说话、四组倾听，站坐分别绘制。仅在既有主线分镜中调用，未加入轮换。读档和倒回不重复交易，送鱼师傅恢复到双袋落地、坐等的画面。

| 人物与分层源稿 | 帧 / 段 | 造型与表演 | 实机画面 |
|---|---|---|---|
| [东口卖鱼人](../../assets/aseprite/east_fish/side.aseprite) | 202 / 27 | 赭色头巾、短胡子、围裙。站在摊后比画刷牙，俯身靠近阿禾手里的喇叭 | [鱼摊](../window-cast/scrub.png) · [喇叭](../window-cast/pitch.png) |
| [替工头订时间的人](../../assets/aseprite/time_buyer/side.aseprite) | 211 / 28 | 窄框眼镜、砖红盘扣外套。点杯底的钱，随选择再付一笔或抽回钱 | [同框](../window-cast/tapcash.png) · [再付](../window-cast/sell.png) · [提饭赶车](../window-cast/rush.png) · [水印](../window-cast/withdraw.png) |
| [送活鱼的师傅](../../assets/aseprite/fish_carrier/side.aseprite) | 204 / 28 | 针织帽、防水衣、双手负重。左右袋口对齐握点，等待时低头看表 | [等人](../window-cast/carrier.png) · [进出全程](../window-cast/carrier.gif) |
| [旧港带看人](../../assets/aseprite/port_guide/side.aseprite) | 193 / 27 | 低髻、发簪和梅紫外套。全景里手指碰图两次，随后收手让湊说话 | [放大](../window-cast/zoom.png) · [让开](../window-cast/yieldmap.png) |
| [影院售票姑娘](../../assets/aseprite/ticket_clerk/side.aseprite) | 196 / 27 | 短发、双星夹和红制服。窗框遮挡下身，牌子与票由场景负责 | [翻牌](../window-cast/pass.png) · [理票根](../window-cast/tear.png) |

## 复用与验收

```powershell
python tools/character_brief.py 送鱼师傅 --scene clock --labels
powershell.exe -NoProfile -ExecutionPolicy Bypass -File assets/aseprite/export-story-cast.ps1 -Window
python tools/preview_chapter_cast.py --window --standalone ../WindowCast.html
```

批处理按现有源稿导出。仅当 Lua 有修改且已保留手修稿时，先单独运行 `./assets/aseprite/export.ps1 -Character time_buyer -RebuildSource`，把角色键换成实际对象。重导后刷新 Godot 纹理。通用负重接口见 `diners/rig.lua` 的 `d.loaded`，分镜通过 `sequence` 串联非循环段，最后用 `exit_to` 指定出口。角色卡中带道具的行走、落座、等待和起身都可列入 `prop_tags`。

在[隔离工程](../TESTING.md)以 30 fps 运行 `tests/window_cast.tscn`，英文追加 `-- --en`。两种语言各 587 项通过。录制时使用 1152×648、`-- --capture=截图目录 --steps=帧目录`，再运行 `python tools/preview_chapter_cast.py --window --record 帧目录`。检查 11 段实机动画、分支、可选前句、回看、存档恢复、现金和库存。五份源稿、五张图集、五份运行数据、对照图及试演数据共 17 项重复导出哈希一致。美术观感待作者试玩。
