# Bar Story · 吧台故事

![A night at the counter](docs/screenshots/bar-room-en.png)

## Project Overview

Bar Story is a small narrative restaurant game built in Godot 4.8. Explore a city block from above, spend an evening behind a shared counter, then wind down in a side-view apartment. The game uses one continuous save across all three spaces.

## Gameplay

- **Morning** — Gather ingredients, take an optional errand from the neighbor or visit the underground market via the north stairs. Select one to four dishes. The starting pantry lets you open the bar immediately through the south door.
- **Evening** — Watch the former owner when the last guest arrives. Talk to a diner, take an order, choose a station and cook. An extra ingredient changes the final tags. A finished plate stays on the worktop until you collect it. Click the diner again to serve.
- **Closing** — Check sales and tips. Choose **Go home** to finish service or **Save & return to title** to keep the shift in progress.
- **Home** — Read the actual closing receipt, inspect the radio or sleep. Confirming sleep advances the date, restocks the market and refreshes the harvest. Cash, supplies and story flags carry over.

![The apartment after closing](docs/screenshots/bar-home-en.png)

## Controls

| Place | Controls |
| --- | --- |
| City | WASD or arrows to move, E to interact, or click a destination. B for inventory, R for recipes, M for the menu. Esc backs out. |
| Bar | Click people and tools. E or Enter advances dialogue. B opens the pantry, O shows orders. Keys 1–3 select the wok, grill and pot. Key 4 selects the prep board from day three. Space can time the heat. |
| Apartment | Click an object or walk with A/D and press E. Close the terminal with Esc or ×. Confirm Sleep to start the next day. |

## Technical Features

- [GameState](game_state.gd) owns the phase, clock, maps, ledger and save slot. Travel, purchases, gathering and service advance the clock. Reading dialogue never costs a game hour.
- [World data](restaurant/world.json) defines the two daytime spaces, an optional errand, daytime characters and the first inbox entry. [Counter data](restaurant/counter.json) separates actor profiles from temporary conversations.
- [Service](counter/service.gd) reserves ingredients against the [recipe catalog](restaurant/catalog.json), runs concurrent station jobs and saves each guest’s order, plate and payment. Reloading does not charge for ingredients twice.

## How to Run

Import `project.godot` in Godot 4.8 and press F5. For Windows, extract the complete ZIP and launch `BarStory.exe` beside its PCK. For Web, serve the extracted folder over HTTP. See [build notes](docs/Build.md).

English is the default. Windows offers Chinese in the top-left corner. New game asks before replacing progress. Continue shows the saved day and location. The game can import an earlier V3 morning when the new slot is empty. Old saves remain in their original file.

Run the two halves of the replay from separate processes, using the same unused test slot. Test slots are isolated from regular saves.

```sh
godot --headless --fixed-fps 30 res://tests/counter_story.tscn -- --slot=local_check
godot --headless --fixed-fps 30 res://tests/counter_story.tscn -- --slot=local_check --resume
```

## Development Status

The playable loop has two daytime maps, three recurring diners, nine ingredients, eleven recipes and a private room. One short errand and sample exchanges exercise the story flags. The narrative, cast designs, music and final art are open. Older top-down dinner scenes remain available for regression tests. See the [implementation and playtest report](docs/Bar-Story.md).

## Contributions

The author chose the three spaces, visual perspectives, character constraints, day structure and interactions, and tested earlier prototypes. OpenAI Codex assisted with implementation, temporary graphics and text, localization, tests, packaging and documentation. [Author exercises](docs/Author-lab.md) remain proposed work.

## Credits

- [Godot Engine](https://godotengine.org/license/) and its contributors, MIT. Local release archives include the matching engine license and bundled dependency notices.
- [Godot logo](https://github.com/godotengine/godot/blob/master/LOGO_LICENSE.md) by Andrea Calabró, [CC BY 4.0](https://creativecommons.org/licenses/by/4.0/). The default icon is retained for early study scenes only. The game uses a project-specific bowl icon.
- Project art includes the existing player placeholder, geometric sprites and scripted scenery. Temporary day and dinner loops, dialogue sounds and short cues are synthesized in GDScript. No external music, sample packs, font files or plugins were added. UI text uses available system fonts or Godot's fallback.
- Restaurant management games including *Touhou Mystia's Izakaya* informed the design brief. No assets, characters, dialogue or code from that game are included.
