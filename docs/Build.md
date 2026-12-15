# Local builds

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
