# 本地版本归档

## V3.2.1 起

1. 在 `project.godot` 的同一配置段维护 `application/config/version` 和 `application/config/build_date`。日期按实际构建日固定为 `YYYY.MM.DD`，启动不改。Windows 预设启用 `author_playtest`，使试玩版存档和设置独立。保留 [V3.2 历史记录](V3.2.md)与旧构建目录。
2. 完成[隔离回归](TESTING.md)，检查工作树与差异，提交准备构建的源文件。安装匹配的 Windows x64 / Web 模板，确认 Godot 目录中有 LICENSE.txt 和 COPYRIGHT.txt。
3. 在项目根目录使用 Python 3.11 或更高版本和 Git。下例导出两种平台，省略 `--web` 时只导出 Windows。

```powershell
python tools/archive_release.py --godot 'D:\steam\steamapps\common\Godot Engine\godot.windows.opt.tools.64.exe' --web
```

工具导出当前 HEAD 到独立临时目录，检查构建日期、Git bundle 和导入日志。默认输出为工程同级 `Releases/V<版本号>/`。重复构建时传入新的外部 `--output` 父目录，已有包或同名记录会保留。

|位置|用途|
|---|---|
|Source|源码 ZIP 和提交历史 bundle。直接解压 ZIP 即可导入项目。恢复历史时在新的空目录执行 `git init`、`git fetch <bundle 文件路径> HEAD`、`git switch -c recovered FETCH_HEAD`。|
|Windows、Web|附 Godot 和字体授权说明的压缩包及解压比对目录。Windows 需 EXE、PCK 同目录，Web 用本地 HTTP 打开。|
|Verification|构建日志。另存回归输出、截图、实际 EXE 运行记录和可选 Web 结果。|
|ReleaseNotes.md、SHA256SUMS.txt|构建提交、日期和文件指纹。补记验收结果及已知问题。可在归档目录执行 `Get-FileHash` 核对。|

包生成后再从解压目录运行，检查版本、入口和隔离路径，按 [TESTING](TESTING.md) 签收。2026.12.30 整理后的 Windows 导出包含 62 份运行时 JSON。请对照 [资源目录](../assets/README.md) 核对当前及旧版首夜、角色帧表、经营和地图数据。文档晚于构建提交时可附加最终文档快照，保留实际构建来源。工程内不提交归档、运行日志、测试截屏或玩家文件。

当前主干包含 Noto Sans SC 字体子集。手动导出后另将 [NotoSansSC-OFL.txt](../assets/fonts/NotoSansSC-OFL.txt) 放在 Windows 与 Web 分发目录内。归档脚本已包含此步骤。[上游字库许可](https://github.com/google/fonts/blob/main/ofl/notosanssc/OFL.txt)

## 历史构建方法 · Chapter One

下方原始命令和路径仅作历史记录。请勿用它们覆盖既有版本。

Use the Godot 4.8 release templates matching your editor. Run these from the project root with Godot on your PATH. Create `build/ChapterOne/windows` and `build/ChapterOne/web` first, with an empty `build/.gdignore` so the editor does not import output files.

```sh
godot --headless --import
godot --headless --export-release "Windows Desktop" build/ChapterOne/windows/BarStory.exe
godot --headless --export-release Web build/ChapterOne/web/index.html
```

The two presets in [export_presets.cfg](../export_presets.cfg) include the six runtime JSON files, including chapter.json, and exclude old studies, tests, docs and build folders. The Windows preset targets x86-64 with a separate PCK. Keep the EXE and PCK together. The executable has no publisher signature.

The Web preset uses Compatibility rendering, GDScript, WebGL 2 and a single-threaded template. Serve the Web directory over HTTP. Opening the file directly can block resource loading. For a local check, run `python -m http.server 8000 --bind 127.0.0.1 --directory build/ChapterOne/web` and visit [localhost](http://127.0.0.1:8000). Click inside the player before using keys. Save persistence depends on browser storage and origin.

Before sharing either build, include the matching engine's LICENSE.txt and COPYRIGHT.txt as Godot-LICENSE.txt and Godot-COPYRIGHT.txt in each directory. The Bar Story local packages include those notices. Zip the files inside each directory at the root of its archive. The Web archive must have index.html and all its companion files at the top level. For an itch.io draft, choose HTML, mark the Web ZIP as playable in the browser, use 1152 × 648 or a 16:9 frame and enable fullscreen. Check the private preview before deciding whether to publish.

- [Godot Web export guide](https://docs.godotengine.org/en/stable/tutorials/export/exporting_for_web.html)
- [itch.io HTML5 upload guide](https://itch.io/docs/creators/html5)
- [Engine notices](https://godotengine.org/license/)
