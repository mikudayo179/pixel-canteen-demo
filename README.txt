像素食堂 · Godot 经营 Demo
开发交付记录｜2026-12-13

运行
打开本目录的 project.godot，按 F5，从「开始经营」进入。已在 Windows 上使用
Godot 4.8.stable.steam 验证。当前交付是可运行工程，没有制作 Windows 安装包或网页发布包。

怎么玩
1. WASD 或方向键移动，E 互动。白天靠近食材按 E 采集，或在地图上方的商人处鼠标购买。
2. B 打开背包，R 打开菜谱，M 配置今晚菜单。最多选 4 道，至少选 1 道。
   备好货后，到地图下方的食堂入口按 E。白天准备不限时，只有采集消耗体力。
3. 夜间顾客入座后，走近按 E 接单。普通食客点一道菜，特殊食客只指定一种口味；
   接单提示会说明喜好和忌口。右上角订单板显示订单和剩余时间。
4. 到对应厨具按 E，用鼠标选菜，确认基础食材，可选加 1 份额外食材。
   开始后可以转身使用另一台厨具。进度条进入火候区间时，可按空格提升品质。
5. 菜出锅后回厨具按 E 取餐。Q 或鼠标下拉菜单切换手中餐品；靠近目标顾客按 E 上菜。
6. 22:00 停止进客，最多留 42 秒处理剩余订单。营业结束后按 Enter 或点结算，
   再选择「进入下一天」。Esc 先关闭已打开的界面，游戏内无窗口时打开暂停菜单。

实现范围
- 白天实物采集点、每日体力、可滚动商店/背包/菜谱/营业菜单、地图碰撞与交互提示。
- 9 种食材、11 道菜谱；开局可选 8 道，第二天新增 1 道，第三天新增 2 道。
- 炒锅、烤炉、汤锅都有独立进度，可并行烹饪。第三天开放冷拌台。
- 加料改变成品标签；计时和火候影响品质。菜会留在厨具上，取走才能再次使用该厨具。
- 顾客按频率走进店和入座，预约座位直到离店。初始 3 桌，第三天追加第 4 桌。
- 每份订单独立记录顾客、等待、结果和实际菜品。普通点指定料理，特殊点口味。
  送错菜保留餐品，不收钱；超时会离开。五级满意度影响实收、小费和熟客关系值。
- 按天显示接待、成功/失败订单、菜品收入、小费、食材消耗、采购成本、净利润和平均满意度。
  菜品收入与小费分别显示；采购成本按当日实际支出计，净利润按现金收支算。
- 可以经营到第三天以后。新档和每个白天起点自动存档，保存库存、菜单、资金、关系与累计经营。
  退出后从上一个白天开始，未结算的操作会重做。开发测试场景不用正式存档。
  本版存档为 user://restaurant_progress.cfg，原型 canteen_save.json 保留且不会被替换。

工程文件（不含 Godot 自动生成的 .uid）
修改
  project.godot
  player.gd、player.tscn
  daytime.gd、daytime.tscn
  nighttime.gd、nighttime.tscn
  main_menu.gd、main_menu.tscn
  day_summary.gd、day_summary.tscn
  game_state.gd、tests/nighttime_test.gd
  TODO.txt
新增
  day_prep_panel.gd、README.txt
  restaurant/catalog.gd、restaurant/catalog.json
  restaurant/checkpoint.gd、restaurant/restaurant_theme.tres
  restaurant/guests/dining_guest.gd、dining_guest.tscn
  restaurant/guests/guest_manager.gd、guest_manager.tscn
  restaurant/guests/guest_order.gd、profiles.json
  restaurant/kitchen/cooking_station.gd、cooking_station.tscn
  restaurant/kitchen/recipe_panel.gd、recipe_panel.tscn
  restaurant/kitchen/night_pause.gd、night_pause.tscn
  tests/restaurant_smoke.gd、tests/restaurant_smoke.tscn

实际验证
- Godot 4.8 导入工程成功，没有脚本、资源读取或导入报错。
- 在 Godot 的无窗口模式和 Windows 图形模式分别跑通 100 项断言。
  按实际场景顺序完成三次经营日，进入第四天，从主菜单读回第四天。
- 验证采集、购物、菜单、移动与碰撞、成品标签、火候、独立上菜和小费、隔天存档、库存保留。
- 验证食材不足不扣料，满座不重叠，厨具忙时不重复开锅，送错餐保留餐品，等待超时，
  打烊时还有订单以及连续开店不叠加顾客和账目。验证第 3 天解锁后的冷拌台实际出餐。
- 测试过程中加速了客流，主动将时钟推进到打烊边界，未进行三天自然时长的人类盲测。
  可用 F6 打开 tests/daytime_test.tscn 或 tests/nighttime_test.tscn 单独试验；
  自动化测试入口为 tests/restaurant_smoke.tscn，并使用独立临时存档。

限制与后续
- 目前角色、店内和地图仍用自有占位像素素材。顾客沿固定入口/桌位路径走，
  大改地图后需要改路径；尚未做动态避让。新版每次到访供应一份订单，
  旧原型的连续点餐和占位剧情保留在旧代码/场景，暂未接入新版经营。
- 顾客关系值已经记录和保存，后续可让关系影响回头率、特殊订单或商人折扣。
  可继续扩充菜谱、季节性食材、菜单轮换和装修成长。
- 尚未验证发布包或其他平台。如需导出，先让导出预设包含 **/*.json；
  食材、菜谱和口味配置均由运行时读取。
- 可恢复副本：E:/Game_1205/canteen-backup-20261213-173435
  副本含所有原始工程文件和资源，排除了 Godot 可重建的 .godot 缓存。
