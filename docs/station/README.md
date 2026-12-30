# 15　旧站北口、撤走的柜子与退鞋

[人物落脚与遮挡复查](../map-review/clearance/README.md)　梅姐从排班栏和搁板之间经过。 下方早期截图留作制作记录。

[首轮衔接复测](../map-review/index.html#12)　问证阶段用旧站北口，傍晚画面改标退鞋口。按原画面的早晚状态恢复，旧柜仍是异地插镜。

[无字站厅](01-empty.png) · [实际对白框](02-overlay.png) · [异地旧柜](03-locker.png) · [退鞋口](04-hatch.png)

![站厅](01-empty.png)
![证亮，排班空栏](06-lit.png)

| 异地原柜 | 退鞋口 |
|---|---|
| ![凹痕与接线](locker-detail.png) | ![鞋带留在外面](hatch-detail.png) |

复用港口回忆的剧情键、湊和梅姐原有站位、说听与进场。中午只交问一个班的信，下午梅姐走入时插入[异地接线](05-cable.png)，插镜收起并等人到位后才亮证。回退和续玩直接复原当前句。傍晚[第一次](07-close1.png)和[第二次](07-close2.png)小门合拢，随后[鞋带收进](08-quote.png)，[报价时鞋仍在](09-price.png)。未确认退款。借笔、抵柱与捅鞋带不增加专用角色动作。窗口没有独立办事员角色。站位与插镜时长待作者审阅。

[环境脚本](../../assets/maps/story/station.gd)与[分层](layers/)使用 384 × 216 原点。新绘天光 Morning 或 Sky（傍晚）、Hall、Prints、Letter、Roster、Shelf、Badge、Light、Water、Locker、Cable、Hatch、Shoes、Left、Right、Lace。Light 仅盖在证件上。Locker 与 Cable 在左侧作独立插镜。晚间撤下证件和排班栏再放小门。没有新入口或存档字段。

[专项测试](../../tests/station.gd)按[隔离方法](../TESTING.md)固定 30 帧，图形模式附加 `-- --capture=<空目录>`。35 项通过。主线覆盖 101 场，连续性覆盖 795 句及变体。
