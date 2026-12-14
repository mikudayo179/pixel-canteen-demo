# Pixel Canteen

![An evening shift with two diners](docs/screenshots/service.png)

## Project Overview

Pixel Canteen is a small top-down restaurant game built with Godot 4.8 and GDScript. Spend the morning gathering or buying ingredients, then run a dinner shift on foot. Some diners name a dish. Others give you a taste to work with.

## Gameplay

- Start with a stocked pantry. Gather from either garden or visit the market at the north end. Choose one to four dishes. Walk south and interact at the canteen door.
- Take an order at a table. A named dish must match exactly. A taste ticket accepts any listed dish with the requested final tag. The plus and minus signs show preferences.
- At a station, choose a dish and optionally add one ingredient. The preview shows compatible tables, market cost and quality. Comparing recipes pauses the shift. After confirming, you can work at another station.
- Pick up the finished plate and hand it to the diner. A wrong delivery stays on your tray. Service stops admitting new diners at 22:00. Finish outstanding tickets before last call expires.
- Check the closing receipt. Unused ingredients and cash carry over. Day two adds a recipe. Day three adds two more, the prep counter and a fourth table.

## Controls

| Input | Action |
| --- | --- |
| WASD or arrows | Move |
| E | Gather, shop, enter, take an order, use a station, pick up or serve |
| B / R / M | Pantry, recipe book, dinner menu during prep |
| Mouse | Select dishes, ingredients and buttons |
| Space | Optional timing bonus near a working station, between the two marks |
| Q | Cycle plates on your tray |
| Esc | Close a panel or pause |
| Enter | View the receipt after service |

## Technical Features

Ingredient and recipe data live in [catalog.json](restaurant/catalog.json). Each station runs its own job and holds one finished dish. Ticket generation checks remaining stock after accounting for existing orders, jobs and plates. Guest state, order matching and payments have separate implementations. [Technical notes and test results](docs/Review.md) describe the trade-offs.

## How to Run

Import `project.godot` in Godot 4.8, wait for import, then press F5. For a local Windows build, extract the entire ZIP and launch `PixelCanteen.exe` beside its PCK. For Web, serve the extracted files over HTTP in a desktop browser with WebGL 2. See [Build notes](docs/Build.md).

The interface starts in English. Windows offers Chinese on the title screen using installed fonts. A checkpoint is written at the start of each morning. Leaving mid-shift loses that day's changes. New game asks before replacing a checkpoint.

After importing, run the regression and paced first-shift tests from the project root with Godot on PATH.

```sh
godot --headless --fixed-fps 30 res://tests/restaurant_smoke.tscn
godot --headless --fixed-fps 30 res://tests/first_shift.tscn
```

## Development Status

Playable prototype with 9 ingredients and 11 recipes. Desktop keyboard and mouse are required. The story, final art, dynamic navigation and long-term economy remain open. The original learning scenes are retained in source and excluded from release builds. No public launch is implied by the export presets.

## Contributions

The project author chose the day/night structure, gathering and trade, stamina, physical pickup and the focus on guest interactions. The author also tested earlier prototypes and reported design issues. OpenAI Codex assisted with substantial implementation, refactoring, visual work, localization, tests, packaging and documentation. The [author exercises](docs/Author-lab.md) are future work. They are not claimed as completed contributions.

## Credits

- [Godot Engine](https://godotengine.org/license/) and its contributors, MIT. Local release archives include the matching engine license and bundled dependency notices.
- [Godot logo](https://github.com/godotengine/godot/blob/master/LOGO_LICENSE.md) by Andrea Calabró, [CC BY 4.0](https://creativecommons.org/licenses/by/4.0/). The default icon is retained for early study scenes only. The game uses a project-specific bowl icon.
- Project art includes the existing player placeholder, geometric sprites and scripted scenery. Short cues are synthesized in GDScript. No external music, sample packs, font files or plugins were added. UI text uses available system fonts or Godot's fallback.
- Restaurant management games including *Touhou Mystia's Izakaya* informed the design brief. No assets, characters, dialogue or code from that game are included.
