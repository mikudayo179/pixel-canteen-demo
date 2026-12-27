# 19　街对面三楼看球的面馆

[无字空景](01-empty.png) · [真实界面](02-overlay.png) · [逐帧对照](index.html) · [备选内景](09-room.png)

R186 游戏沿用原吧台。对街位置、窗雾、手划的线和内景布置取自通读稿，供作者审阅。门外全景用于放大对照，内景只供看座位，游戏没有新增入口或切镜。

## 从吧台看对街

- 复用 07 的门铃、把手、吧台、角色和机器。在门玻璃 (18,62) 的空隙加 30×63 像素，三楼窗在顶部。02 的远楼绘制用于门外对照，07 的窗、椅、桌绘制用于内景草图。
- 新画沿街三层和外梯、临窗四人剪影、茶壶、雾和举手划痕。内景放空架、插座、搭衣椅和淡绿墙光。右端的人伏桌，原店机器始终没有上楼入画。
- [干净](street-clear.png) → [蒙雾](street-mist.png) → [划线](05-street.png)。透明图层按 [Clean](layers/Clean.png)、[Table](layers/Table.png)、[Mist](layers/Mist.png)、[Trace](layers/Trace.png)、[Frame](layers/Frame.png) 顺序原位叠放。空楼只保留首尾两层。

## 路线复核

| 选择 | 第一晚 | 隔天 | 一周后 |
| --- | --- | --- | --- |
| 借桌 | [uniform 验件](06-uniform.png) | ribs 按人装盒 | projector 且 lent 才显示。第 1、2、3 句依次为[清窗](03-clear.png)、[窗雾](04-mist.png)、[歪线](02-overlay.png)，之后保持。 |
| 不借 | [football 仍在原位](07-football.png) | ribs 按人装盒 | [together 四人和原机器](08-together.png)，没有三楼窗。 |

隔离工程运行 tests/upstairs.tscn，追加 `-- --capture=已创建的绝对目录` 导出审稿图。Godot 4.8 GL 30 帧专项 41 项通过，含按分支装盒、前后翻页、从进度重建、角色在位和无关场次隐藏。没有改对白、查物、角色源稿或存档。
