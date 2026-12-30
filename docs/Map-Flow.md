# 《层间食堂》剧情与地图衔接图

第一轮 · 任务原名《吧台故事》 · [地图审查](Story-Map-Audit.md) · [缺口与工时](Map-Backlog.md) · [逐场人物与进出](immersion/map-scenes.md) · [全部选项与停点](immersion/flow.md)

**从南门进店，往北下市场。** 第一次玩只需要认这两个方向。周三可以先开店，收店时再回想上午。主动阅读和普通营业共用一份剧情进度，主菜单试演单独运行。

## 1　玩家实际能走到哪里

实线表示进出场景或正常经营动作。虚线仅是就地交互。标题、序章与夜间收店为脚本入口或出口。街区和市场是 [world.json](../assets/maps/world.json) 中的两张自由移动地图，住所用独立室内控制，食堂用吧台经营。

```mermaid
flowchart TD
    New["新游戏 · 周二"] --> Pro["独白 → 食堂门口答话 → 绕台接钥匙"]
    Pro --> First["18:00 原店开门 · 首夜五单"]
    First --> Chip["林澄离开 · 收好芯片 · 解锁序列号"]
    Chip --> Night["关灯 → 23:00 住所"]
    Night -->|睡觉| Home["08:00 住所 · 照片、电脑、收音机"]
    Home -->|出门| Street["09 下层街区 · 中央十字路"]
    Street -->|北排西侧 · 白天可回家| Home
    Street -->|北梯下楼 · 10 分钟| Market["10 地下市场 · 北柜台买货"]
    Market -->|南梯上楼 · 10 分钟| Street
    Street -.-> Side["街坊带米 · 两侧采集 · 调整菜单"]
    Street -.-> Lock["换乘站检修 · 维修站与诊所旧委托"]
    Street --> Door["南门 · 佐伯食堂"]
    Door -->|周三赴约| Lin["10:50 或实际晚到时刻 · 林澄"]
    Lin -->|主动回街| Street
    Door -->|先开店或平日| Shift["18:00 营业 · 接单、做饭、交餐、结账"]
    Shift --> Close{"收店 · 还要接正文吗"}
    Close -->|正式结局前| Story["沿剧情进度接到本夜停点"]
    Close -->|已通关自由营业| Night
    Story -->|关灯| Night
```

- 步行不走钟。采集 15 分钟、购买 5 分钟。带米要先接委托并进过市场，再把一份米交回街坊。已有米可用，货架只供辨认。地下不显示 J。
- 新档周二顺序为陶叔 → 绿夹克 → 江岚 → 红围巾 → 林澄。前一位结清或挂账后再接下一位。首夜口味、江岚欠款、芯片保管各自留下记录。
- 周四陶叔、林澄回访与周五江岚还账看实际相识和欠款，按周轮转。验件车、屋顶、旧港和影院没有街区入口。街面远车与闸机通行权限互不影响。
- 图中 08:00 仅指睡醒时刻。白天折返住所沿用当天时钟。经营日与剧情里的周几分别计时，先开店不会把当天时钟拨回上午。

## 2　经营怎样接入正文

```mermaid
flowchart TD
    Entry{"周三南门"} -->|赴约| Lin["noodles → wrist"]
    Entry -->|先营业| Work["普通营业"]
    Lin -->|读号或退还后可回街| Street["白天街区 · 存剧情位置与经营时间"]
    Street -->|进店| Work
    Street -->|符合进度时可按 J| Read["白天先读 · 经营暂停"]
    Read -->|随时回街| Street
    Work -->|熄火后| Mark{"核对当晚剧情进度"}
    Mark -->|未赴约| Recall["回想周三上午 · 从 noodles 开始"]
    Mark -->|读过一部分| Resume["继续原句、查物或选项"]
    Mark -->|上一停点已完成| Next["前往下一场 · 接入本夜真实交餐结果"]
    Recall --> Pause["抵达停点或结局"]
    Resume --> Pause
    Next --> Pause
    Pause -->|关灯| Home["回住所 · 睡醒再营业"]
    Pause -->|暂歇可重谈| Retry["从周日晚饭重谈"]
    Retry --> Pause
    Menu["主菜单"] -.-> Preview["主线试演 · 不写档 · 直接从 noodles 开始"]
    Menu -.-> Replay["已解锁的周三回看 · 保留旧约见室"]
```

| 玩家刚刚做过什么 | 下一次看见什么 | 应保护的状态 |
|---|---|---|
| 先营业或先赴约 | 前者当夜回想林澄，后者若在订饭后回街，当晚已可接三只饭盒 | 周三早到按约定时间，晚到显示到店时间。没有确认读取就不显示原号结果 |
| 在吧台交出一盘煎豆腐 | boxes 省去重复装盒，eleven 问辣椒。没交则留预订或空单 | 开火、持盘、交付、收款分开。旧档保留原顺序 |
| 营业时已把饭交给提饭人 | 直接递饭接 stop，故意拖延接 sell。未交在 payment 选 | 杯底钱不进餐费。只有交餐当下做出的选择可以替代正文决定 |
| 主动阅读或收店续读 | 白天到 break_after 可先回街。收店另有 night_pause，原进度停在句末，下一夜从副本接续 | 查物和未决选项不会被替选。存读档不重结订单。正式尾声后才解除每夜续读 |

## 3　第一至四章的镜头与消息来源

实线为叙事推进，包括同地换机位。虚线标明梦、回忆、通话或观众独知的内容。所有图均为新档，省略的同地对白详见[分场表](immersion/flow.md)。

```mermaid
flowchart TD
    N["1 · 07 吃面 → 看工装牌"] -->|读号| R["reader · 店内离线复读，听过修一提醒才在侧门"]
    R -.-> O["02 檐外由林澄通话 → 回门口订饭"]
    N -->|退还| G["giveback · 午后托人订饭"]
    O --> B["2 · 07 两徒弟与球迷 → 魏师傅 → 折页"]
    G --> B
    B --> H["08 住所 · 旧答复"]
    H -.-> Han["韩启明仅在联络窗"]
    H -->|再看一份| Hole["hole · 退件与孔位"]
    H -.-> Dream["玻璃梦 → 闹铃"]
    Hole -.-> Dream
    Dream -.-> Old["04 当年值班室 · seven → blanket"]
    Old --> P["07 现在 · 同伴、旧单 → 3 · 门口试视线"]
    P --> L{"lend · 借窗桌吗"}
    L -->|借| U["uniform → ribs → projector"]
    U -.-> U2["19 对街三楼仅从门玻璃看见"]
    L -->|不借| F["football → ribs → together · 原店看球"]
    U --> T["tell → confide 或 quiet"]
    F --> T
    T -.-> Company["04 当年交报告 → 六行 → 回信"]
    Company -->|已坦白要找谁| Father["father · 修一"]
    Company -->|未说| Rec["08 当晚录音"]
    Father --> Rec
    Rec -.-> Kid["05 童年东口 → 11 车尾 → 05 开市"]
    Kid --> Tape["08 tape · 录音留在家里"]
    Tape -->|补署| Sign["04 后来签自己名字"]
    Tape -->|关掉| D["4 · 07 煎饺重逢"]
    Sign --> D
    D -->|等同伴叫名| Wait["wait · 卷门半开"]
    D -->|当众喊旧名| Name["name → delivery · 门外交货"]
    Name -->|亲自道歉| Roof["01 屋顶候位"]
    Name -->|不追去| Far["distant · 照常收空箱"]
    Wait -->|不留| Far
    Roof -->|不留| Far
    Wait -->|留十分钟| Ten["ten → child → father_msg"]
    Roof -->|留十分钟| Ten
    Ten --> Invite["invite · 邀电影"]
    Ten --> Safe["safe · 只报平安"]
    Ten -.-> Flat["不托话 · 13 当年看房"]
    Invite --> Mei["5 · 周六食堂门槛"]
    Safe --> Mei
    Flat --> Mei
    Far --> Mei
```

新档 invite 和 safe 直接接周六。旧档带 legacy_door 的两路仍经过 flat。带 legacy_table 的旧档沿用原先的借桌顺序。14 干坞、17 本人核验门外及 19 的三楼内景只供审稿。

## 4　第五章与四尾声

```mermaid
flowchart TD
    Mei["02 梅姐在门槛"] -.-> Past["15 当年补证、退鞋 → 16 父子分开、湊独自停号"]
    Past --> Page["回门口 page"]
    Page -.-> Call["陆闻打给韩或梅姐自己到檐外问"]
    Call --> Q["07 邱文海 → 交两份饭 → 捎话或只贴价格"]
    Q -->|邀电影或只报平安| Msg["tickets 或 safe_msg · 单独跟修一说"]
    Msg --> Wash["有私谈 · wash"]
    Q -->|私谈但不托话| Wash
    Q -->|没有私谈| No["no_wash"]
    Wash -->|说实情| Plate["水槽 water → plate"]
    Wash -->|只谈价| Price["price · 盘留架上"]
    No --> Sun["周日下面 → 叫号往事"]
    Price --> Sun
    Plate --> Sun
    Sun -.-> Terms["terms · 门外电话，约定今晚答复或 limit"]
    Terms --> Cart["01 两班试送意愿"]
    Cart -.-> Pot["20 另一家的汤锅照"]
    Cart -->|说实情才还盘| Return["07 return_plate"]
    Return --> Hour["sunday → hour · 晚八点四十起谈"]
    Cart -->|未带走盘| Hour
    Hour --> Ref["refuse"]
    Hour --> Sit["sit"]
    Ref --> Meal["meal · A"]
    Ref -->|先前答应给回话且此时选代理| Agent["04 agent 交旧案签代理 → 03 depot 对账 · C"]
    Sit --> Clock["clock 按小时 · B"]
    Sit --> Kitchen["18 kitchen 看隔壁空灶"]
    Kitchen -->|折返| Clock
    Kitchen -->|签三个月| Expand["01 expand 试盒、第二班加入 · 扩店"]
    Meal --> Thu["周四 · 07 留票或刮霜"]
    Clock --> Thu
    Agent --> Thu
    Expand --> Thu
    Thu -.->|仅 movie 观众跟随父子| Film["06 影院 → 12 平桥"]
    Film --> Fork{"按经营决定汇合"}
    Thu -->|无邀约| Fork
    Fork --> A["A after_a · 灯火依旧"]
    Fork --> B["B after_b · 有 truth 才到 tang → talk · 没有招牌的交易所"]
    Fork --> C["C after_c · 03 货栈 → shoe · 自己的名字"]
    Fork --> Pay["扩店 payment · 提饭时是否拖延"]
    Pay -->|先递饭| Stop["stop 暂歇"]
    Pay -->|拖两分钟| Rent["sell → 18 rent"]
    Rent -->|转租| Sub["sublet 暂歇"]
    Rent -->|继续租| Cargo["01 cargo · 查两张票"]
    Cargo --> Ask["ask 分开问"]
    Cargo --> Short["short 只问吃不吃"]
    Ask --> Refund["refund 暂歇"]
    Short --> Refund
    Short -->|两号都转交| Lost["lost · 开格、催号、改订"]
    Lost -.-> Photos["20 半点才收到桌面与桌下两照"]
    Lost --> D["D 07 close → 02 last · 最后一晚"]
```

- 影院赴约只看 movie，陆闻留店。平桥之后按相同经营标记分路。收店续读从停点出发，扩店未约电影或暂歇重谈后可略过周四段，直接读取相同经营结果。试演与主动阅读仍按普通分场顺序。
- C 的第六天在货栈翻收条，第七天本人核验由该处回述，后来才见两份不同结果。B 只有说出实情才出现老唐。D 的 23:58 是远端开格，午夜与一刻为催号，半点才到相片。三处暂歇都能回周日，不亮通关标记。
- [分支实现](../restaurant/mainline.gd) · [夜间续接](../restaurant/chapter.gd) · [真实交餐](../counter/daily.gd) · [镜头与提示](../counter/mainline.gd) · [经营日期](../game_state.gd) · [地点和委托](../assets/maps/world.json)
