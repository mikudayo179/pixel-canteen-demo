# Aseprite 角色工具

在项目根目录打开 PowerShell。默认命令保留所有分层手修，从已保存的源稿导出各视角的 PNG、帧数据、运行时映射和预览，并在独立的 Aseprite 进程中重新打开源稿做像素核对。运行游戏只需要 Godot 资源。

```powershell
.\tools\aseprite\export.ps1 -Character luwen
```

已测 Aseprite 1.3.18.7 x64、Lua 5.4、API 42。脚本默认检查本机 Steam 安装路径，然后查找 PATH，可用 `-Aseprite 'C:\路径\Aseprite.exe'` 指定程序。无需插件。切换角色前先检查下列同名输出路径，避免与已有资源重名。

| 路径 | 内容 |
|---|---|
| `tools/aseprite/<id>/` | `config.json`、每个视角的可编辑 `.aseprite` 及 CLI 直接导出的同名 `.json`。另有选用的 Lua 绘制模块 |
| `assets/characters/<id>/` | 未裁切 RGBA 图集，可选择额外导出前景与背层 |
| `restaurant/<id>.json` | 根据当前导出帧矩形和时间计算的动作、事件、方向与锚点，沿用现有餐馆 JSON 导出范围 |
| `docs/<id>/` | 首帧 1 倍与 4 倍 PNG、指定标签的 4 倍 GIF。游戏截图由测试单独采集 |

## 新角色

1. 用稳定身份创建独立目录，如 `tools/aseprite/cook_demo/`。复制并精简 [陆闻配置](luwen/config.json)，仅保留实际要用的视角。ID 使用小写英文字母开头，后面可用小写字母、数字和下划线。
2. 每个视角以文件名为键。指定格宽高 `width/height`、原点和落脚基线坐标 `origin/foot`、方向顺序 `dirs`。按行排时 `order=rows`、`span` 为列数，按列排时 `order=columns`、`span` 为行数。需要台面分层时，`front` 填写源稿中绘在台面上的图层名。前层合成必须与整图一致。
3. 在 `clips` 中写标签前缀和事件 `when`。默认对每个方向建立 `动作_方向` 标签，指定 `dir` 后只建该方向，事件也不再追加方向。每帧对应一个 `ms` 数字。它设定生成时长与帧数，手修后以源稿的实际逐帧时长为准。增加或删减帧时同步修改数组长度。默认循环，单次动作设 `once=true`。行走用 `stride` 指定整个周期的实际移动距离。将要导出 GIF 的完整标签填入 `preview`。
4. `grip` 为每帧握持点相对原点的偏移，按左向填写，右向自动反转横坐标。`release` 为松手的首个帧索引，从 0 计，之前的每帧各给一个握持点。`contact` 为特定方向的接触点偏移。不要把菜、提示或灯光画进人物。
5. 手工绘制时，给每个视角提供同名原生 RGB 源稿，使用前进标签覆盖所有帧，每个动作单独成段。保存后执行默认命令，将 `-Character` 改为新 ID。工具会检查源稿、图集、透明边界、落脚、重复帧、帧格、层合成和标签覆盖。当前示例针对脚底接地的人物，坐姿或离地动作要先定义相应的支点校验。
6. 在隔离工程导入，确认使用最近邻与无损导入，保留新 PNG 的 `.import`。参考 [陆闻接入](../../docs/LuWen.md) 选择真实触发事件。新 NPC 按稳定的 `profile.id` 选择资源。脚本不会把新角色自动绑定到现有客人或改动剧情。

## 从绘制代码重建

**以下开关会重写该角色的全部同名源稿。** 只在首次生成或确认手修已经另存后使用。

```powershell
.\tools\aseprite\export.ps1 -Character luwen -RebuildSource
```

`generate.lua` 负责建画布、分层、时长和标签。角色目录提供 `palette.lua` 中的单字符与 RGB 对照，以及每个视角的绘制模块。模块返回图层列表 `layers`、动作次序 `order` 和 `draw(p, action, dir, step, spec)`。帧序号 `step` 从 1 开始，可用 `p.layer`、`p.dot`、`p.stamp`、`p.line`、`p.rows` 和 `p.box` 在目标像素格绘制。`space=origin` 采用相对原点的左向造型，俯视小格可用 `mirror_grid`。用 `p.right` 另画非对称配件，参考 [工作装](luwen/side.lua) 和 [共用身体的便装](luwen/home.lua)。同一工具支持后续人物的配置、建稿、导出与校验，造型与动作设计仍需逐人绘制。
