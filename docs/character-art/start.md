# 角色制作速查

在主工程根目录执行。先看本次角色卡与最近反馈，再按任务取一小段证据。无需读完历史会话。

```powershell
python tools/character_brief.py 提饭人
python tools/character_brief.py 末客 --scene last --labels
python tools/character_brief.py 蓝衣验件员 --scene uniform --lines
python tools/character_brief.py 送鱼师傅 --scene clock --labels
python tools/character_brief.py --case 7 16 29
```

- 先区分本人、其他年龄、通话、回忆、转述。提示表显示过滤前的行与布局，坐标还会受镜头和场景脚本影响。正文命中只供定位。首夜看 `assets/story/supper.json` 和 `counter/saeki.gd`，日常看 `assets/story/saeki.json`，白天看 `assets/maps/world.json`。[待办](roster.md)只在选角时查。
- 用[陆闻](../luwen/side-4.png)定像素密度。[同组对照图](../ledger-cast/lineup.png)先辨发型、肩宽、衣摆和手上物，再看脸。陆闻回家换[家居服](../luwen/home-4.png)。新增人物独立画外形、说听节奏与习惯，只做真的会出镜的视角。作者新反馈优先。
- 仅街区用 `seller`，日常食客用 `guest_green`。主线顾客参考 `meal_runner`，访客参考 `frozen_vendor`，前后分层参考 `last_rider`。按[短表方法](../../assets/aseprite/README.md#主线角色短表)复用配置。普通重导保留 Aseprite 手修，`-RebuildSource` 会覆盖源稿。
- `assets/characters/expressions.json` 按说话、倾听、专属动作选标签。前台顾客按 `profile.id`，主线按当前场的 `cast_directions` 或 `story_directions` 接入。沿用剧情、经营、存档和轮换。
- [负重行走和分支演出](window-cast.md)用 `window_cast`。先到选择前一句，再真的点击分支，首帧与读档的落点要分开检查。改 Lua 后先用 `-RebuildSource` 重建对应源稿，保留手工改过的图层副本，随后批量导出并重导 Godot 纹理。
- [回忆形象](flashbacks.md)按身份与场次切换。先查 `counter/flashbacks.gd`，再查 `assets/aseprite/past/<角色键>.lua` 收录的动作。换装同样要跑正常时间线，特别是同一地点、同一人物的前后两次到访。
- 按[隔离方法](../TESTING.md)跑命令列出的专项及 `continuity`。新批次可继承 [actor_checks.gd](../../tests/actor_checks.gd)，见[这五位的测试](../../tests/ledger_cast.gd)。用原速、逐帧、真实对白框测前进、快进、回退、续玩。核对首帧、接触帧、等翻页的尾帧。

| 发生什么 | 用 `--case` 只查这些 | 复用位置 |
|---|---|---|
| 走路或坐下发飘 | 1、7、24 | `check_walk.lua`、`stool.lua`。末步接坐姿，先承重再收脚，起身另验 |
| 眯眼、脸瘦、表情重复 | 8、11、17 | `diners/features.lua` 和 `acting.lua`。脸型、眉眼、口型分开调 |
| 抱碗、交臂、筷子被挡 | 6、16、23、27 | `check_meal.lua` 加实际菜品。手腕分开，筷尖到口，手撤回再收盘 |
| 通讯录正确但气泡用旧脸 | 28 | `home/device.gd` 按行查发言人。复测江岚、陶叔的混合对话和旧档 |
| 手上物重复或人突然出现 | 9、21、25、26、27 | `release` 交接，`enter_from` 仅向前走，`settled` 恢复已完成的姿势 |

交付时更新对应角色页和新案例，新增一组时同步预览名单与检索入口，再跑 `python tools/character_brief.py --check`。只记录变化与证据。技术通过与作者认可分开写。
