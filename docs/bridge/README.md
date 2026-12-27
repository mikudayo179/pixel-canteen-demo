# 12　散场平桥与货道岔口

[无字构图](01-empty.png) · [实际对白框](02-overlay.png) · [06 影院](../cinema/README.md)

![输送带尽头、凹口和岔路](01-empty.png)
![父子在栏杆边](02-overlay.png)

| 出桥 | 等广告 | 分开后 |
|---|---|---|
| [第一道](03-light1.png) · [第二道](03-light2.png) · [第三道](03-light3.png) | [手中](04-hand.png) · [翘边](05-rail.png) · [换画](06-wait.png) | [起步](07-step.png) · [上梯](08-stairs.png) · [再叫一次](09-call.png) · [回头](10-turn.png) |

## 复用和补画

沿用影院的 cinema 机位、远楼、父子角色和唯一一枚「慢」。补画[分层](layers/)均以 384 × 216 左上角为原点。按 Bridge、Socks 或 Cup、Belt、Strip1 至 Strip3、Bay、Rail、Fork、Sticker 顺序叠放。三道灯依次亮起的空景见[一](belt-1.png)、[二](belt-2.png)、[三](belt-3.png)。

扶手和动面止于 x105。静止凹口在 x106 至 223，过路从前方绕过。父子停在 x131、189，修一上梯至 x264，许平沿下方货道走到 x337 回头。复用站姿和步态，修一先下桥，回身等许平。省去专用拉手、插兜和人群动画。广告轮换、岔口距离与走位待作者审阅。

## 路线与复测

沿用 thursday 的赴约条件，经 cinema 进入 bridge。下周约定留在对白里。未改地址簿、任务、街区入口、存档或账本线路。按[隔离方法](../TESTING.md)以固定 30 帧跑 [bridge](../../tests/bridge.gd) 和 [cinema](../../tests/cinema.gd)，图形模式附加 `-- --capture=<空目录>` 导出图片。平桥 36 项、影院 110 项通过，连续性覆盖 101 场 795 句及变体。
