# 层间食堂 · 下次从这里接手

只读本页，再按任务搜一个场名或事件键。新裁定优先，改完同步本页中变化的句子。验证记录留在报告里。

新档住所终端采用[住所私信二稿](../终端闲聊工作语料/README.md)，七位来信人、十一个话题。作者确认店外留言、修一和韩启明私人号、梅姐先获许可、江岚与陶叔各自的生活细节、周五还款同场接话。玩家选句才发，过期留记录。正文和头像见 assets/story/messages.json，收店与时限看 restaurant/mail.gd、game_state.gd，回访看 counter/daily.gd。call 和 own 的插句只对带 run.mail 的档生效，同步检查两套 directions。改动后跑 tests/private_mail、mail_route、continuity 和原路线。

终端翻译在显示时读取 assets/story/english.json。改私信、旧档片段、人物档案或回访时同步原文键与英文，存档仍保存原句和选择。跑 tests/terminal_language 检查中英切换、联系人预览、回复和旧档。周三主线的 noodles、wrist、reader、outside、giveback、boxes 通过 assets/story/mainline_en.json 按分场和完整原句显示英文。演出、条件判断与存档保留原值，后续场次仍为中文。改原文时对照说话人、情境变体和查物，跑 tests/en_review、reading 和 mainline。

不带 run.mail 的旧档保留[本机片段](../third/Stories.md)，不从旧照片、人物档案或旧回访推断收发。旧内容在 assets/story/evenings.json，档案和事实看 restaurant/notebook.gd，提示看 home/apartment.gd，目录看 home/device.gd。旧版测试为 tests/terminal 和 evenings。

主工程运行 `python tools/map_context.py noodles --lines` 可只看一场对白与演出，把 noodles 换成分场键。用 `Select-String -Path docs/immersion/flow.md -Pattern "\bnoodles\b"` 查对应的入口和去向。

## 作者已定

- 游戏名《层间食堂》。标志在上下两层冷色建筑之间留一间暖黄色小食堂。故事里的「佐伯食堂」保留原名。
- 固定成年陆闻，先在门口见佐伯修一，再到台后。童年不占正式开场。R001–005 依次为 B、B、C、D、B。陆闻替家里提饭，为热煎豆腐早到，替湊量绳催修一腾手。两人后来互相顶手吃热饭。接店为重新被当作自己人、被需要和信任。请修一来吃晚饭是次因。答应掌灶与办成交接分开。家庭、饭钱、旧交、童年触发仍开放。
- 编剧知情不等于角色知情。修一早年牵线、孩子帮阿禾、成年陆闻交报告是三件事。陆闻明知暴露风险，提交时不知牵涉湊。企业扩大审查，催促湊自主退出。离职后权限有限，陆闻无监视顾客的任务。修一与儿子最后见过，没说尽。归来者确为本人，可不接续旧身份。过去固定，四个尾声无正史。
- 食堂在下层交通节点附近，靠多年信用和各方需要保持中立。食客可以不说、不求助。湊喜欢的座位别人也能坐。
- 陆闻亲历的旁白、独白和查物优先用「我」，连续动作可省主语。对白保留发言人键，别人叫他和本人署名可用陆闻。本人不在的独立场景保留外部视角，别把观众看到的事写成他知道的事。
- 正式结局前，每个营业夜都要推进主线。不能靠街区 J、主动闲聊、特定菜、收入或好感才能接上。普通食客可以穿插，不能独占一晚。暂歇不算通关，正式结局后才可以一直只经营。
- 先经营再揭密。先让玩家见异常，允许不问。做饭计时中不插台词。梦只用本人记忆。核对物件的用途与城市条件、设备离线权限、在场者及消息来源。用动作和日常口语，删重复解释。

## 玩法版 · 实装可调，待作者试玩

- 2026.12.30 收官版。新档首夜陶叔的单子保留少盐要求，江岚、林澄的固定汤面直接开火，三碗汤面手取。绿夹克、红围巾自动端起，收钱后边离席边接下一位。旧三表保持原顺序。次日起，取餐会选中原顾客，仍要按上菜、分装或当场决定是否拖住提饭人。取下一锅可以接在交付动作后，查看别桌和取消收店不撤销送餐。在途存档用 sitting.handoff 和 delay_plate，恢复只认当前托盘与仍在等餐的同一人。料理预览和开火共用 counter/service.gd 的 plan_order。
- 街区主动读到分场停点，第一项「先看」只推进剧情，第二项回街区并保留经营时间。实交的盒饭才回收辣椒。借桌、录音、重逢、跑腿、人物回访和尾声用本次剧情区的可玩稿，身份、结局数与触发条件沿用原版，措辞待作者确认。

- 场次与进出看[逐场索引](map-scenes.md)和[地图关系](../Map-Flow.md)。南门可先备货或营业，赴约回街保留脚下位置。automatic_target 只管实际去向，正常阅读不再常驻下一幕预告。改动后跑 tests/map_links.tscn。

- [第二轮验收](../Story-Polish.md) · [实机对照](../ui-review/index.html) · [阅读规范](../UI-GUIDELINES.md)。首夜、日常与五章共用 counter/reader.gd。空姓名不补标题，跨时空提示短显，thoughts 按原始行号维护。首夜现场对白只留在阅读历史。改文后加跑 tests/reading.tscn，屋顶验两张票不能被选项挡住。以下调整仍待作者试玩。
- 英文名暂用 The Diner Between Floors。主菜单标志见 `restaurant/title_logo.tscn` 和 `assets/brand/`，随语言切换。旧存档目录和文件名保持不变。
- 最短入口看[32 项与两路实测](service-review.md)，按动机查[每场一句](player-scenes.md)。本地对照影片在 `E:\Game_1205\PlayDriven_a74\验收\index.html`。上次入口中的 214 条和 177 条均为历史版。
- 做完这一单，再想下一顿。客人同意吃饭、见人、付费、交取饭号分别判断。用餐时不抢按钮。营业里的真交付优先，收店接没做的部分。灶上与托盘均不等于交付，交付也不等于收款。周四加豆腐看开火时有无余料，三只自带饭盒只煎一盘。预订不编造辣椒。借桌不占吧台。提饭人只在交餐时决定拖不拖，杯底钱不并入餐费。
- 五章现行顺序以 flow.md 为准。窗外看座 → 借桌 → 排骨与看球 → 旧信。只有获准才传话，拒绝私聊也能继续。改旧游标先看 restaurant/mainline.gd 的 service_version 和 tests/story_resume。旧拍点不直接套新选择。

- 作者最新要求是简化操作，优先保留自然的对白和过渡。不要靠「等到某人」「继续接下一位」来推进。上一版删减幅度仍待作者试玩，补删前先核上下句、在场者和道具。
- 周二见 assets/story/saeki.json 序章、counter/saeki.gd 接店、assets/story/supper.json 同一晚连续营业。陶叔 → 绿夹克 → 江岚 → 红围巾 → 林澄。普通单一键开火，做好点上菜。不加人物介绍。修一叫出陶叔前只显示背箱子的客人。次日拌面、周四陶叔和林澄可选闲聊、周五旧账看 counter/daily.gd。用身份记账，座位可复用。
- 读档用 chapter.night_rows。paced、continuous、service_first 齐全用本版。缺最后一个用 supper_v2.json。只有 paced 用 supper_v1.json，无 paced 用 tuesday.json。旧表行序冻结。
- 周三赴约或先开店见 counter/block.gd。restaurant/chapter.gd 的 next_service_story 取进度副本，counter/daily.gd 收店时接回主线，counter/mainline.gd 负责读档与关灯。街区 J 可提前读。assets/story/mainline.json 的 break_after 是共用停点，night_pause 只在收店生效。故事日期与营业时钟分开。改完跑 tests/immersion.tscn 的 --route=B，另跑 --route=C --trade 复测赴约。
- [首夜和跨日](night.md) · [按场查前置](flow.md) · [运行与回归](README.md#复测) · [五章十二轮](review-12.md) · [首夜取舍](supper-review.md) · [本版试读](service-read.md)。改旁白时同步核对 assets/story/story_directions.json 的 cue、说话人与条件。改分场后运行 `python tools/story_audit.py --write`。新档测 immersion，旧档测 saeki。作者原话仅有争议时查本机 `D:\Orca\食堂经营-demo\剧情创作\story_lab` 下的 `02-handover/CANON.md`、`09-playread/KNOWLEDGE.md`。
