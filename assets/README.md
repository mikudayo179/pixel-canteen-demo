# 《层间食堂》资源目录

[下载 Windows 试玩版](https://github.com/mikudayo179/pixel-canteen-demo/releases/tag/v3.2.1-playtest.20261230) · [项目首页](../README.md) · [开发文档](../docs/README.md)

| 要找的内容 | 资源文件 | 编辑与核对 |
| --- | --- | --- |
| 街区、地下市场、食堂、住所及主线场景 | [地图绘制脚本与世界数据](maps/) | [分场、机位与实机图](../docs/Mainline-Maps.md) |
| 角色图集、表情、动作锚点 | [运行时角色](characters/) | [按人物与身份查找](../docs/character-art/roster.md) |
| 角色原画、图层、调色板及导出工具 | [Aseprite 源稿](aseprite/) | [制作速查](../docs/character-art/start.md) |
| 序章、首夜、五章主线、终端、旧档事件表 | [剧本与演出数据](story/) | [剧情依据](../docs/STORY.md) · [按分场查条件](../docs/immersion/flow.md) |
| 背景音乐 | [15 首 OGG](music/) | [场景与曲目对应](../docs/Music.md) · [鸣谢](../鸣谢.txt) |
| 图标、中英文标题和标题背景 | [双语标志](brand/) · [标题画面](title/) | [标题场景](../main_menu.tscn) |
| 字体 | [Noto Sans SC](fonts/) | [字体许可](fonts/NotoSansSC-OFL.txt) |
| 食材、菜谱与旧版顾客档案 | [经营数据](data/) | [本版菜单、轮换与初始库存](story/saeki.json) |

## 从一个角色找到对应源稿

同一人物在 `characters` 和 `aseprite` 下共用目录名。以陆闻为例，运行时查看[侧面图集](characters/luwen/side.png)和[动作帧表](characters/luwen/atlas.json)，手绘分层保存在[源稿目录](aseprite/luwen/)。45 组运行时资源中包含两组童年形象。直接按角色姓名查找可用 `python tools/character_brief.py 陆闻`。

## 维护

从仓库根目录运行工具。Aseprite 子目录内的 `.gdignore` 让 Godot 跳过制作源稿。新增运行时 JSON 时核对 [Windows 与 Web 的导出范围](../export_presets.cfg)。将脚本连同对应的 `.uid` 一起移动，保留图片及音频的 `.import` 设置。
