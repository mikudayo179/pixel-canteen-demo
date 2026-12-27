# 五章分场与触发核查

[首夜及跨日条件](night.md) · [制作入口](START.md)

由 `python tools/story_audit.py --write` 生成。从 noodles 读起。括号为前置，! 表示未设置，＋表示写入。自动出口取首个满足者。地点栏是故事时间，经营时钟独立。

|章 · 场名|地点|镜头类别|交互与去向|主动停点|回店话头|
|---|---|---|---|---|---|
|1 · 十点五十 noodles|周三上午　·　佐伯食堂|lin|wrist|||
|1 · 工装检验牌 wrist|内侧案板　·　午市前|lin|选择 → reader＋read、giveback|||
|1 · 只读原号 reader|吧台下　·　旧终端|lin|查物 ×2 → outside|||
|1 · 铜网外 outside|佐伯食堂　·　门里门外|day|boxes|当晚，两个徒弟来了|boxes|
|1 · 原件归还 giveback|内侧案板　·　营业前|lin|boxes|当晚，两个徒弟来了|boxes|
|2 · 不吃葱的那桌 boxes|当晚　·　佐伯食堂|bar|已交餐免查，预订或旧档查物 ×2 → eleven|几天后，再见那两个徒弟|onion|
|2 · 十一点五十七 eleven|几天后　·　晚饭|bar|leaflet|||
|2 · 床底下的凭条 leaflet|食堂　·　结账|bar|home|收摊，回家给老同事回话||
|2 · 家里 home|换乘口通话后　·　住所|home|选择 → hole＋checked、dream|||
|2 · 签字齐全 hole|住所　·　旧答复|home|查物 ×2 → dream|||
|2 · 一块玻璃 dream|夜里　·　梦|home|seven|||
|2 · 那一年，七分钟 seven|几年前　·　公司值班室|office|查物 ×2 → blanket|||
|2 · 一车被子 blanket|当年　·　公司值班室|office|partner|回到食堂，等魏师傅来||
|2 · 再给两成 partner|现在　·　梦醒当天傍晚|bar|oldbill|||
|2 · 一张合领单 oldbill|食堂　·　排风扇响|bar|curtain|||
|3 · 从门口能看见吗 curtain|食堂　·　隔天有验件车|owner|lend|仅收店时停||
|3 · 代收 tell|食堂　·　客人走后|owner|选择 → confide＋told、quiet|||
|3 · 找人 confide|食堂　·　吧台尽头|owner|report|||
|3 · 最后一张桌 quiet|打烊后　·　食堂|bar|report|||
|3 · 那一年，后面那些 report|退钱那年　·　公司|office|six|仅收店时停||
|3 · 两处签名 six|次日　·　担保部|office|reply|||
|3 · 回信 reply|几周后　·　公司|office|father（told）、lend（legacy_table）、record|仅收店时停||
|3 · 想找的是谁 father|现在　·　食堂|owner|lend（legacy_table）、record|回家，给那封旧信补一句话||
|3 · 窗边那桌 lend|次日晚饭前　·　靠窗那桌|day|选择 → uniform＋lent、football|||
|3 · 翻起来的凳子 uniform|当晚　·　八点四十|bar|ribs|隔天，给他们装排骨||
|3 · 没撒葱 football|当晚　·　七点|bar|ribs|隔天，给他们装排骨||
|3 · 二十二 ribs|隔天　·　第一趟排骨|bar|查物 ×3 → projector（lent）、together|||
|3 · 人齐了 projector|一个礼拜后　·　食堂|owner|record（legacy_table）、tell|收起放映器，跟修一算算那张桌||
|3 · 人齐了 together|一个礼拜后　·　食堂|owner|record（legacy_table）、tell|收起放映器，跟修一算算那张桌|replay|
|3 · 没发出去的那份 record|夜里　·　住所|home|fish|||
|3 · 请再走一遍 fish|小时候　·　东口黄棚|east|heads|||
|3 · 十一个 heads|东口　·　试车那天|east|查物 ×2 → first|||
|3 · 第一声 first|开市　·　早车|east|tape|||
|3 · 留在家里 tape|现在　·　录音还开着|home|选择 → sign＋signed、dumpling|||
|3 · 七分钟 sign|菜市通话后　·　次周公司|office|dumpling|仅收店时停||
|4 · 六个角 dumpling|隔了个周末　·　快收店|bar|选择 → wait、name＋called|||
|4 · 一人一半 wait|食堂　·　靠门那桌|bar|选择 → ten＋private、distant|||
|4 · 一声 name|食堂　·　靠门那桌|bar|delivery|隔天，去门外收货||
|4 · 再送货 delivery|食堂门外　·　隔天|day|选择 → roof＋sorry、distant|||
|4 · 还差三个 roof|屋顶装卸台　·　客梯旁|roof|选择 → ten＋private、distant|||
|4 · 下趟见 distant|食堂　·　卷门下|bar|mei|周六早晨，开门||
|4 · 十分钟 ten|食堂　·　收摊饭|bar|child|||
|4 · 那个小姑娘 child|食堂　·　隔壁落闸|bar|father_msg|||
|4 · 下午场 father_msg|十分钟到了　·　卷门下|bar|选择 → invite＋movie、safe＋safe、flat|||
|4 · 只问一回 invite|食堂　·　门边|bar|mei|周六早上，给梅姐腾张椅子||
|4 · 一句话 safe|食堂　·　门边|bar|mei|周六早上，给梅姐腾张椅子||
|4 · 那一年，旧港的房 flat|当年　·　湊看房|port|mei|周六早晨，开门||
|5 · 多出来的五天 mei|周六早晨　·　门槛|day|shoes|||
|5 · 那一年，六个早班 shoes|旧港　·　梅姐领到工鞋那天|port|ladder|||
|5 · 还剩几天 ladder|当晚　·　梯子旁|port|page|||
|5 · 按住一页 page|现在　·　门槛里外|day|选择 → call＋call、own|||
|5 · 一页的价钱 call|门外　·　腕灯亮起|day|qiu|晚饭前，收起折页||
|5 · 门外 own|食堂　·　午前|day|qiu|晚饭前，收起折页||
|5 · 北线的夜饭 qiu|周六　·　晚饭前|bar|handoff|||
|5 · 六点一刻 handoff|食堂　·　铃响|bar|选择 → relay＋relayed、leave_msg|||
|5 · 捎句话 relay|食堂　·　门口|bar|tickets（movie）、safe_msg（safe）、wash（private）、no_wash|仅收店时停||
|5 · 一天多少钱 leave_msg|食堂　·　门口|bar|tickets（movie）、safe_msg（safe）、wash（private）、no_wash|仅收店时停||
|5 · 两张便宜票 tickets|周六　·　单独跟修一说|owner|wash|||
|5 · 报平安 safe_msg|周六　·　单独跟修一说|owner|wash|||
|5 · 按趟算 no_wash|周六　·　收摊前|bar|noodle|周日，给梅姐下面||
|5 · 许平的价钱 wash|周六　·　收摊饭|bar|选择 → water＋truth、price|||
|5 · 水流小了一点 water|周六　·　水槽边|bar|plate|||
|5 · 盘底的水 plate|周六　·　水槽边|bar|noodle|周日，给梅姐下面||
|5 · 明晚再谈 price|周六　·　收摊后|bar|noodle|周日，给梅姐下面||
|5 · 干拌，大碗 noodle|周日下午　·　佐伯食堂|day|number|||
|5 · 六四九 number|周日　·　面还在锅里|day|terms|||
|5 · 替谁签字 terms|门外　·　电话|day|选择 → cart＋promised、limit|||
|5 · 再往下 limit|周日　·　下午|day|cart|||
|5 · 一锅汤 cart|周日傍晚　·　过桥的车|roof|return_plate（truth）、sunday|仅收店时停||
|5 · 还盘子 return_plate|周日晚饭后　·　店里只剩两人|bar|sunday|||
|5 · 九点以前 sunday|周日晚八点四十　·　靠窗小桌|bar|hour|||
|5 · 八点五十一 hour|周日　·　还剩九分钟|bar|选择 → refuse、sit|||
|5 · 桌子空出来 refuse|周日　·　八点五十三|bar|选择 → meal＋supper、agent（promised）＋agent|||
|5 · 怎么算 sit|周日　·　八点五十四|bar|选择 → clock＋clock、kitchen|||
|5 · 第二间厨房 kitchen|还剩四分钟　·　隔壁|bar|选择 → clock＋clock、expand＋expand|||
|5 · 灯火依旧 meal|定线以后　·　次日晚饭|bar|thursday|仅收店时停||
|5 · 等人的价钱 clock|当晚　·　九点以前|bar|thursday|仅收店时停||
|5 · 自己的名字 agent|周一　·　公司|office|查物 ×2 → depot|周三，去货栈对账||
|5 · 搬库那个月 depot|周三夜里　·　货栈|depot|thursday|周四下午，回店里||
|5 · 一边一锅 expand|周一到周三　·　屋顶装卸台|roof|thursday|周四，回店里||
|5 · 周四 thursday|店里　·　下午场开映前|bar|cinema（movie）、after_a（supper）、after_b（clock）、after_c（agent）、payment|||
|5 · 下午场 cinema|周四　·　影院售票窗|cinema|bridge|||
|5 · 下一场 bridge|散场　·　平桥栏杆边|cinema|after_a（supper）、after_b（clock）、after_c（agent）、payment|仅收店时停||
|5 · 灯火依旧 after_a|一季快完　·　佐伯食堂|bar|灯火依旧|||
|5 · 没有招牌的交易所 after_b|过了半个月　·　食堂|bar|tang（truth）、talk|||
|5 · 两张原单 tang|早饭后　·　最后一位客人走了|bar|talk|||
|5 · 没有招牌的交易所 talk|月底　·　菜单背面|bar|没有招牌的交易所|||
|5 · 两张收条 after_c|周六　·　第六天　·　旧港货栈|depot|shoe|||
|5 · 自己的名字 shoe|两个月后　·　佐伯食堂|bar|自己的名字|||
|5 · 够我收钱了 payment|周末　·　两班都交了饭钱|bar|已递餐沿用现场决定，未递餐选择 → sell＋sold、stop|||
|5 · 两分钟 sell|次日　·　六点一刻|bar|rent|||
|5 · 量门 rent|月底　·　隔壁厨房|bar|选择 → sublet、cargo＋kept|||
|5 · 两格票 cargo|屋顶　·　装车后|roof|选择 → 查物 ×2 → ask、short|||
|5 · 还有一班呢 short|屋顶　·　散热片背后|roof|选择 → refund、lost＋sent|||
|5 · 两班分开问 ask|屋顶　·　车走以后|roof|refund|||
|5 · 原路退还 refund|屋顶　·　夜里|roof|暂歇|||
|5 · 当晚收灶 sublet|月底　·　隔壁厨房|bar|暂歇|||
|5 · 先递饭 stop|六点一刻　·　食堂|bar|暂歇|||
|5 · 十一点五十八 lost|当夜　·　屋顶|roof|close|最后一天，回食堂||
|5 · 七天半 close|佐伯食堂　·　最后一天|bar|last|||
|5 · 最后一晚 last|食堂门口　·　换乘口亮了|dark|最后一晚|||
