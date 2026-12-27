# 18　隔壁厨房与传菜口

[无字构图](01-empty.png) · [真实对白框](02-overlay.png) · [切换预览](index.html)

![空灶与共墙](01-empty.png)
![量门与两锅](08-measure.png)

- 看灶沿用原吧台，右侧以门框内的局部表现隔壁空灶。墙仍完整。[折返按小时](06-exit0.png)回到窗桌，[签三个月](06-exit1.png)先去屋顶试车。
- 月底才在原店看见[两锅同滚](03-both.png)。沿用卖冻肉的[比宽](07-width.png)、估高和量门。放弃转租接 cargo，现场没有冷柜。
- [收尺](09-sublet.png)后保留开口和灯，只留原锅试算。说到改订单时才[划单并摆一箱](10-carton.png)。[先递饭](pause-stop.png)、[让租](pause-sublet.png)、[退领工钱](pause-refund.png)分别暂歇。只有 lost 接 close。

## 分层与验证

复用 [07 内场](../dining/README.md)、原门框、吧台、灶具和角色，原锅中心 x366。新绘[局部层](layers/)共用 384 × 216 原点。看灶叠 Wall、Door、Wet。月末叠 Wall、Kitchen、Opening、Boxes、Ladle、FarPot、NearPot。让租撤 FarPot，依次补 Recount 和 Carton。保留判断分支的原始场次，未新增操作、扣款或存档项。空灶视角、开口高度和收尺位置待作者审阅。

[专项测试](../../tests/annex.gd)按[隔离方法](../TESTING.md)固定 30 帧，图形模式附加 `-- --capture=<空目录>`。42 项通过。食堂内场 61 项、屋顶 56 项、相关角色 632 项通过，主线覆盖 101 场，连续性 795 句及变体。
