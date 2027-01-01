# 剧本与演出数据

从[剧情制作入口](../../docs/immersion/START.md)查看作者裁定及当前实现。剧透内容包括分支条件和结局。

| 入口 | 作用 |
| --- | --- |
| [saeki.json](saeki.json) | 序章、接店、天气、菜单、客人和跨日来访 |
| [supper.json](supper.json) | 新档首夜。按实际接单、烹饪与上菜事件推进 |
| [mainline.json](mainline.json) | 从周三开始的主线。按场次 ID 查台词、查物、选择和出口 |
| [cast_directions.json](cast_directions.json) · [story_directions.json](story_directions.json) | 对应场次的出场、动作、站位和表情提示 |
| [messages.json](messages.json) | 新档住所私信二稿、回店短句、八人图集裁切。见[时机与旧档说明](../../docs/终端闲聊工作语料/README.md) |
| [evenings.json](evenings.json) | 旧档本机片段的 24 集日常故事。另见[解锁条件](../../docs/third/Stories.md) |
| [english.json](english.json) | 英文界面、住所私信、人物档案、旧档片段及营业回访 |
| [mainline_en.json](mainline_en.json) | 周三六场主线英文，按场次 ID 和完整原句查找。条件、演出与存档仍以 mainline.json 为准 |
| [counter.json](counter.json) · [chapter.json](chapter.json) | 吧台人物资料及早期章节事件 |

### 旧存档

[章节脚本](../../restaurant/chapter.gd)的 `night_rows` 按存档标记选择首夜数据。旧表 [supper_v2](supper_v2.json)、[supper_v1](supper_v1.json)、[tuesday](tuesday.json) 保持原顺序，便于进行中的存档按原位置续读。

### 查一个分场

从仓库根目录运行 `python tools/map_context.py handoff --lines` 对照原文和演出。修改分场后运行 `python tools/story_audit.py`，再按[隔离测试方法](../../docs/TESTING.md)验证旧档、分支和场景衔接。
