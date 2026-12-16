# Bar Story · 吧台故事

![A night at the counter](docs/screenshots/ch1-shared-en.png)

## Project Overview

Bar Story is a small narrative restaurant game built in Godot 4.8. Explore a city block from above, spend an evening behind a shared counter, then wind down in a side-view apartment. The game uses one continuous save across all three spaces.

## Gameplay

- **First evening** — Start at the door. Take the keys, check four things in the bar and flip the sign. Take the scavenger’s order. At the wok, tick rice and egg, start cooking, collect the finished bowl and serve it to him.
- **At the counter** — Listen to the diners. You can ask the doctor about a part or leave it alone. Closing the bar shows sales and tips. Choose **Go home** to end service or **Save & return to title** to resume mid-shift.
- **At home** — Inspect the photograph, tune the radio and read your messages. Use the bed to advance the date, then select **Go outside**.
- **Next day** — Shop in the north, search the workshop in the southwest or head straight to the bar in the south. The clinic is southeast. Choose up to four dishes for service. Extra ingredients change the dish’s tags.
- **End of Chapter One** — After the second night, read Mail and Archive at home. The optional errand can wait until day three or later.

![The photograph after closing, Chinese interface](docs/screenshots/ch1-photo.png)

## Controls

| Place | Controls |
| --- | --- |
| City | WASD or arrows to move, E to interact, or click a destination. B for inventory, R for recipes, M for the menu. Esc backs out. |
| Bar | Click people and tools. E or Enter advances dialogue. B opens the pantry, O shows orders. Keys 1–3 select the wok, grill and pot. Key 4 selects the prep board from day three. Space can time the heat. |
| Apartment | Click an object or walk with A/D and press E. Close the terminal with Esc or ×. Confirm Sleep to start the next day. |

## Technical Features

- [GameState](game_state.gd) owns the phase, clock, maps, ledger and save slot. Travel, purchases, gathering and service advance the clock. Reading dialogue never costs a game hour.
- [World data](restaurant/world.json) defines the two daytime spaces, an optional errand, daytime characters and the first inbox entry. [Chapter data](restaurant/chapter.json) adds named roles, bilingual dialogue, the opening supplies and the conditions for a shared conversation. [Chapter state](restaurant/chapter.gd) keeps the quest item separate from food and tracks rewards and mail.
- [Service](counter/service.gd) reserves ingredients against the [recipe catalog](restaurant/catalog.json), runs concurrent station jobs and saves each guest’s order, plate and payment. Reloading does not charge for ingredients twice.

## How to Run

Import `project.godot` in Godot 4.8 and press F5. For Windows, extract the complete ZIP and launch `BarStory.exe` beside its PCK. For Web, serve the extracted folder over HTTP. See [build notes](docs/Build.md).

English is the default. Windows offers Chinese in the top-left corner. New game asks before replacing progress. Continue shows the saved day and location. New game starts Chapter One. If the chapter slot is empty, Continue can load an earlier Bar Story shift or V3 morning in its original mode. Old files are retained. The current slot is `user://bar_story_ch1.cfg`.

Run the two halves of the replay from separate processes, using the same unused test slot. Test slots are isolated from regular saves.

```sh
godot --headless --fixed-fps 30 res://tests/chapter.tscn -- --slot=local_check
godot --headless --fixed-fps 30 res://tests/chapter.tscn -- --slot=local_check --resume
```

## Development Status

The first chapter spans two evenings with an optional delayed delivery on the third day. Three regulars share the counter and a fourth guest visits on night two. This is a vertical slice with draft dialogue, temporary art and synthesized sound. See the [Chapter One report and tests](docs/Chapter-One.md) or the [previous prototype notes](docs/Bar-Story.md). The older top-down kitchen and original counter remain available for regression tests.

### Development workspace

On 2026-12-16, development moved to the Orca worktree on branch `stonefish`, starting from `main` at `b1b82e1`. Run `git worktree list` to locate both checkouts before opening `project.godot`.

## Contributions

The author chose the three spaces, visual perspectives, character constraints, day structure and interactions, and tested earlier prototypes. OpenAI Codex assisted with implementation, temporary graphics and text, localization, tests, packaging and documentation. [Author exercises](docs/Author-lab.md) remain proposed work.

## Credits

- [Godot Engine](https://godotengine.org/license/) and its contributors, MIT. Local release archives include the matching engine license and bundled dependency notices.
- [Godot logo](https://github.com/godotengine/godot/blob/master/LOGO_LICENSE.md) by Andrea Calabró, [CC BY 4.0](https://creativecommons.org/licenses/by/4.0/). The default icon is retained for early study scenes only. The game uses a project-specific bowl icon.
- Project art includes the existing player placeholder, geometric sprites and scripted scenery. Temporary city, dinner and radio loops, dialogue sounds and short cues are synthesized in GDScript. No external music, sample packs, font files or plugins were added. UI text uses available system fonts or Godot's fallback.
- Restaurant management games including *Touhou Mystia's Izakaya* informed the design brief. No assets, characters, dialogue or code from that game are included.
