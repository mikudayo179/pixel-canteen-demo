# 层间食堂 · The Diner Between Floors

**V3.2.1 · 2026-12-19**　[开发报告](docs/V3.2.1.md) · [作者试玩表](docs/Playtest-V3.2.1.md) · [测试规范](docs/TESTING.md) · [归档方法](docs/Build.md)

[路线图](docs/ROADMAP.md) · [待办](docs/TODO.md) · [版本记录](docs/CHANGELOG.md) · [问题跟踪](docs/BUGS.md) · [玩法](docs/GAME_DESIGN.md) · [剧情](docs/STORY.md) · [主线试玩与地图核查](docs/Mainline-Maps.md) · [人物](docs/CHARACTERS.md) · [角色制作档案](docs/character-art/README.md)

![A night at the counter](docs/screenshots/saeki-tuesday.png)

## Project Overview

The Diner Between Floors is a narrative restaurant game built in Godot 4.8. Explore a city block from above, spend an evening behind a shared counter, then wind down in a side-view apartment. The game uses one continuous save across all three spaces.

## Gameplay

- **First night** — As Lu Wen, read the journal, take the keys and inspect the fridge, tools, menu and stools. Open the diner. The first evening follows the supplied Chinese script. Choose how to answer guests, season the first bowl, collect each dish at the pot and serve it at the right seat.
- **After hours** — The apartment terminal keeps excerpts of conversations, the ledger and the Serial Number request. Sleep and go south on Wednesday for a provisional meeting with Lin Cheng at 10:50. You can wait if early. Choose **接着谈** to handle the chip, or return to the street and press **J** later.
- **Main story** — The Chinese [R186 adaptation](docs/Mainline-Maps.md) continues through chapter five. Recheck the serial, pack three rib lunches and decide who can hear a message. Four different endings follow the Sunday negotiations. The title's **主线试演** starts on Wednesday without saving.
- **Free service** — Shop in the north or gather ingredients. Set up to four dishes and enter the diner in the south. Take multiple orders. Three stations can work at once. Guests eat before paying. Extra ingredients change the dish’s tags.

![The photograph after closing, Chinese interface](docs/screenshots/ch1-photo.png)

## Controls

| Place | Controls |
| --- | --- |
| City | WASD or arrows to move, E to interact, or click a destination. B for inventory, R for recipes, M for the menu. Esc backs out. |
| Main story | E / Enter or click to advance. Use 1–3 or click a choice or object. Esc saves and exits during normal play. Returning to the street resumes the paused business day. |
| Diner | Click people and tools. E or Enter advances dialogue. Auto read stops at choices and cooking. B opens the pantry, O shows orders. Keys 1–3 select the wok, grill and pot. Key 4 selects the prep board from day three. Space can time the heat. |
| Apartment | Click an object or walk with A/D and press E. Close the terminal with Esc or ×. Confirm Sleep to start the next day. |

## Technical Features

- [GameState](game_state.gd) owns the phase, clock, maps, ledger and save slot. Travel, purchases, gathering and service advance the clock. Reading dialogue never costs a game hour.
- [Tuesday](restaurant/tuesday.json) contains ordered stage cues, dialogue, branch conditions and choice records. [House data](restaurant/saeki.json) supplies the editable opening, pantry additions, weather and visitor rotation. [Chapter state](restaurant/chapter.gd) keeps personal names separate from internal IDs.
- [Service](counter/service.gd) reserves ingredients against the [recipe catalog](restaurant/catalog.json), runs concurrent station jobs and saves each guest’s order, plate and payment. Reloading does not charge for ingredients twice.

## How to Run

Import `project.godot` in Godot 4.8 and press F5. For Windows, extract the complete ZIP and launch `TheDinerBetweenFloors.exe` beside its PCK (archived builds use `BarStory.exe`). For Web, serve the extracted folder over HTTP. See [build notes](docs/Build.md).

V3.2.1 defaults to Chinese on Windows. Switch to English from the title screen. New Game opens the new story. The Windows playtest uses its own `Bar Story Playtest` data directory. The editor retains the original `食堂经营 Demo` directory. Within each directory Continue can resume an older mode if `user://bar_story_v32.cfg` is absent. New Game replaces that directory's current slot after confirmation.

Replay the first night through Friday with an isolated test save. Use A, B or C for the five choices and the three salt settings. Add `--en` for English.

```sh
godot --headless --fixed-fps 30 res://tests/saeki.tscn -- --route=A
```

## Development Status

The supplied V1.0 script covers Tuesday night. The handover and four checks are a provisional substitute for SC-1-02. Wednesday opens with Tuesday memories, then offers the R186 story draft. Its calendar runs separately from free service. Existing V3.2.1 packages predate this addition. The prior [chapter build](docs/Chapter-One.md) and its power module quest remain available for compatibility testing. See the [historical V3.2 test notes](docs/V3.2.md).

### Development workspace

As of 2026-12-19 all code changes, tests and local commits use `main` in `E:\Game_1205\食堂经营-demo`. The 1216 conversation tracks planning and acceptance. Keep its local checkout and the previous `stonefish` checkout for reference. The switch to `stonefish` on 2026-12-16 is recorded in `9540399` (based on `b1b82e1`).

## Contributions

The author supplied the Chinese Tuesday script and chose the three spaces, visual perspectives, character constraints, day structure and interactions, and tested earlier prototypes. OpenAI Codex assisted with implementation, temporary graphics and text, localization, tests, packaging and documentation. [Author exercises](docs/Author-lab.md) remain proposed work.

## Credits

- [Godot Engine](https://godotengine.org/license/) and its contributors, MIT. Local release archives include the matching engine license and bundled dependency notices.
- [Godot logo](https://github.com/godotengine/godot/blob/master/LOGO_LICENSE.md) by Andrea Calabró, [CC BY 4.0](https://creativecommons.org/licenses/by/4.0/). The default icon is retained for early study scenes only. The game uses a project-specific bowl icon.
- Project art includes the existing player placeholder, geometric sprites and scripted scenery. Temporary city, dinner and radio loops, dialogue sounds and short cues are synthesized in GDScript. No external music, sample packs, font files or plugins were added. UI text uses available system fonts or Godot's fallback.
- Restaurant management games including *Touhou Mystia's Izakaya* informed the design brief. No assets, characters, dialogue or code from that game are included.
