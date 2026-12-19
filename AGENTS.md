# 《吧台故事》工程入口

## 先确认工作区

本机开发目录为 `E:\Game_1205\食堂经营-demo`，交付分支为 `main`。先运行 `git worktree list` 与 `git status --short --branch`。Orca 的「角色设计」是另一个工作区，可能停在旧版本。若从其他目录接手，先到主工程读取这里的最新文档。保留用户已有改动和其他工作树。

## 涉及人物美术或动作时

1. 先读[角色制作档案](docs/character-art/README.md)和[首夜人物](docs/CHARACTERS.md)，再找本次角色卡。以作者最新反馈为准，区分已确认内容、候选设计和临时剧情。
2. 先看[陆闻工作装](docs/luwen/side-4.png)、[居家服](docs/luwen/home-4.png)和[原速实录](docs/luwen/scenes/home-walk.gif)，再看[做错过的动作](docs/character-art/cases.md)。沿用像素密度和检查方法，为新人物另定轮廓、衣着、左右特征与步态。
3. 制作时读[Aseprite 工具说明](tools/aseprite/README.md)。普通重导保留手修，`-RebuildSource` 会覆盖同名源稿。先查场景中的实际身份、动作触发与退出，再接入显示。保留原剧情、交易、碰撞和存档行为。
4. 按[测试方法](docs/TESTING.md)使用隔离工程与独立用户目录。检查日志和实机画面。行走要看原速起步、左右往返、停步与逐帧接触，技术结果和作者评价分开记录。
5. 交付时更新对应角色档案，写明本轮反馈、保留项、替换原因、证据和待确认项。可复用的教训补入案例库。按本次授权归档与推送，核实目标分支和远端提交。
