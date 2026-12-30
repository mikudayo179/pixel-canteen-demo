# 那一年 · 五套回忆形象

[并排试演](../flashbacks/preview.html) · [对照图，上排现在、下排回忆](../flashbacks/lineup.png) · [接入规则](../../counter/flashbacks.gd) · [专项](../../tests/flashbacks.gd)

保留原有身份、五官、动作节奏和故事进度。角色卡未指定确切年龄，按剧情里的「几年前」表现，避免把已经有成年儿子的修一画成青年。出场以当时在场的人为准，童年东口继续使用两个孩子的独立资源。

| 人物与分层稿 | 回忆形象 | 出场 | 帧 / 标签 |
|---|---|---|---|
| [陆闻](../../assets/aseprite/luwen/past.aseprite) | 整理刘海，蓝灰短夹克、浅色领口和工牌。保留耳侧细节与手腕终端 | seven、blanket、report、six、reply | 592 / 80 |
| [修一](../../assets/aseprite/shuichi/past.aseprite) | 深灰后梳发、鬓边留灰，淡化额纹，收起围裙和擦布，站姿更直 | ladder 父子在梯子旁 | 478 / 78 |
| [湊](../../assets/aseprite/minato/past.aseprite) | 琥珀色短外套、单肩带，保留分叉额发 | flat、shoes、ladder | 83 / 12 |
| [梅姐](../../assets/aseprite/mei/past.aseprite) | 扎低马尾，绗缝背心和窄袖，保留暖红主色 | shoes 旧站退鞋 | 65 / 9 |
| [韩启明](../../assets/aseprite/han/past.aseprite) | 浅蓝衬衫、同批工牌，保留细框眼镜 | seven、blanket、report | 78 / 14 |

## 怎样复用

在主工程根目录批量重导并更新试演页。默认读取手修过的分层源稿。改 Lua 后先备份手修，再加 `-RebuildSource` 重建这五份回忆版。

```powershell
powershell.exe -NoProfile -ExecutionPolicy Bypass -File assets/aseprite/export-flashbacks.ps1
python tools/preview_flashbacks.py
python tools/preview_flashbacks.py --standalone ../Flashbacks.html
```

1. 先用 `python tools/character_brief.py 修一` 核身份。在 [past](../../assets/aseprite/past) 的角色脚本中按所需姿势选择动作。原版的脸、关节与时长仍由原角色脚本控制。新增动作要检查行走、停步、说话、倾听和道具交接所需的全部标签。
2. 导出时校验标签与原版时长，生成 16 列透明图集和 [起帧表](../../assets/characters/flashbacks.json)。[播放代码](../../restaurant/pixel_track.gd)仅换取图位置。没有给存档增加年代字段。增加人物时同时登记源稿生成列表、导出顺序、试演页和场次。
3. 先核对[值班室](../flashbacks/duty.png)与[回公司签字](../flashbacks/return.png)。同一办公室在 sign、agent 里要恢复现在的服装。工牌太低会被桌沿遮住。再核对[旧站](../flashbacks/shoes.png)、[梯子旁](../flashbacks/ladder.png)和[影院](../flashbacks/cinema.png)。场景复用时检查上一句和重新载入。
4. 按[隔离方法](../TESTING.md)运行 `tests/flashbacks.tscn`，英文加 `-- --en`。录制时以 1152×648、30 fps 加 `-- --capture=截图目录 --steps=空帧目录`，随后 `python tools/preview_flashbacks.py --record 帧目录`。专项检查全部 1,296 个格子、场次与读档切换。视觉观感待作者试玩。
