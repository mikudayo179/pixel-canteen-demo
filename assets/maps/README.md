# 地图与场景

大部分场景由 GDScript 逐层绘制。查场景时先定位构图脚本，再对照实际机位、人物和交互。街区出入口与可行走区域见 [world.json](world.json)，公用绘制函数见 [pixels.gd](pixels.gd)。

| 场景 | 构图入口 | 实机与演出 |
| --- | --- | --- |
| 街区、地下市场 | [街区](district/district_art.gd) · [市场](district/market_layer.gd) | [街区](../../docs/district/README.md) · [市场](../../docs/market/README.md) |
| 食堂、窗桌、侧门雨棚 | [室内](diner/interior.gd) · [窗桌](diner/dining.gd) · [门外](diner/entrance.gd) | [堂食](../../docs/dining/README.md) · [门口](../../docs/entrance/README.md) |
| 住所、终端与梦境 | [起居室](home/interior.gd) · [剧情机位](home/story_room.gd) | [住所](../../docs/residence/README.md) |
| 主线固定视角 | [场景切换](story/story_views.gd) · [全部场景与道具](story/) | [按图查场次](../../docs/immersion/map-scenes.md) · [主线地图表](../../docs/Mainline-Maps.md) |

在项目根目录执行 `python tools/map_context.py 08` 查指定地图，或执行 `python tools/map_context.py handoff --lines` 展开一场对白。实际入镜与遮挡以游戏画面为准。
