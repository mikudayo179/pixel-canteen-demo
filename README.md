# Pixel Canteen

![Three active dinner tickets and a dish ready for pickup](docs/screenshots/v3-ready.png)

## Project Overview

Pixel Canteen is a small top-down restaurant game built with Godot 4.8 and GDScript. Spend the morning gathering or buying ingredients, then run a dinner shift on foot. Some diners name a dish. Others give you a taste to work with.

## Counter story preview

![Three diners sharing the counter](docs/screenshots/counter-en.png)

Choose **Counter story / Preview** on the title screen for a separate, unsaved evening. Walk south from the top-down street. In the side-view room, watch the former owner when the last diner arrives. Click the diners to talk or take orders. A neighbor can respond and remember the conversation. Try serving the guest by the door, then talk to the former owner again.

This small scene uses the existing pantry, menu, cooking timers, flavors, payments and dialogue controls. The author proposed the perspective change and social setting. OpenAI Codex implemented the preview and supplied temporary art and sample lines. The characters’ pasts remain open. See the [prototype walkthrough and tests](docs/Counter-story.md).

## Gameplay

- Start with a stocked pantry. Pick vegetables, chili or mushrooms, visit the pond and farm crates, or enter the north market to buy supplies. Rice, tofu and seasoning come from the shop. Choose one to four dishes. Walk south and interact at the canteen door.
- Take an order at a table. A named dish must match exactly. A taste ticket accepts any listed dish with the requested final tag. The plus and minus signs show preferences.
- At a station, choose a dish and optionally add one ingredient. The preview shows compatible tables, market cost and quality. Comparing recipes pauses the shift. After confirming, you can work at another station.
- Pick up the finished plate and hand it to the diner. A wrong delivery stays on your tray. Service stops admitting new diners at 22:00. Finish outstanding tickets before last call expires.
- Check the closing receipt. Unused ingredients and cash carry over. Day two adds a recipe. Day three adds two more, the prep counter and a fourth table.
- A special diner who likes the meal can leave a small gift the next morning. Each taste profile can send one gift per run.

## Controls

| Input | Action |
| --- | --- |
| WASD or arrows | Move |
| E | Gather, shop, enter, take an order, use a station, pick up or serve |
| B / R / M | Pantry, recipe book, dinner menu during prep |
| Left click | Walk to a point, gather, visit the seller or interact with a diner, order card or station. Select ingredients and dishes in panels. |
| Space | Optional timing bonus near a working station, between the two marks |
| Q | Cycle plates on your tray |
| Esc | Close a panel, leave the market or pause. Adjust music and effects in the pause menu. |
| Enter | View the receipt after service |

## Technical Features

Ingredient and recipe data live in [catalog.json](restaurant/catalog.json). Each station runs its own job and holds one finished dish. Ticket generation checks remaining stock after accounting for existing orders, jobs and plates. Click routes use an eight-pixel A* grid built from room colliders. Keyboard movement cancels a route. Gifts are queued at service and claimed on the following morning. See the [V3 playtest report](docs/Review-V3.md) and [V2 review](docs/Review.md).

## How to Run

Import `project.godot` in Godot 4.8, wait for import, then press F5. For a local Windows build, extract the entire ZIP and launch `PixelCanteen.exe` beside its PCK. For Web, serve the extracted files over HTTP in a desktop browser with WebGL 2. See [Build notes](docs/Build.md).

The interface starts in English. Windows offers Chinese on the title screen using installed fonts. A checkpoint is written at the start of each morning. Leaving mid-shift loses that day's changes. New game asks before replacing a checkpoint.

After importing, run the regression and paced first-shift tests from the project root with Godot on PATH.

```sh
godot --headless --fixed-fps 30 res://tests/restaurant_smoke.tscn
godot --headless --fixed-fps 30 res://tests/first_shift.tscn
godot --headless --fixed-fps 30 res://tests/pointer_shift.tscn
godot res://tests/audio_check.tscn
```

## Development Status

Playable prototype with 9 ingredients and 11 recipes. Designed for desktop play with a mouse and optional keyboard movement. Navigation handles fixed rectangular obstacles. The story, final art, music, controller support and long-term economy remain open. The original learning scenes are retained in source and excluded from release builds. No public launch is implied by the export presets.

## Contributions

The project author chose the day/night structure, gathering and trade, stamina, physical pickup and the focus on guest interactions. The author tested earlier prototypes and requested grid storage, point-and-click movement, clearer tickets, distinct food sources, audio controls and next-day rewards. OpenAI Codex assisted with substantial implementation, refactoring, visual work, localization, tests, packaging and documentation. The [author exercises](docs/Author-lab.md) are future work. They are not claimed as completed contributions.

## Credits

- [Godot Engine](https://godotengine.org/license/) and its contributors, MIT. Local release archives include the matching engine license and bundled dependency notices.
- [Godot logo](https://github.com/godotengine/godot/blob/master/LOGO_LICENSE.md) by Andrea Calabró, [CC BY 4.0](https://creativecommons.org/licenses/by/4.0/). The default icon is retained for early study scenes only. The game uses a project-specific bowl icon.
- Project art includes the existing player placeholder, geometric sprites and scripted scenery. Temporary day and dinner loops, dialogue sounds and short cues are synthesized in GDScript. No external music, sample packs, font files or plugins were added. UI text uses available system fonts or Godot's fallback.
- Restaurant management games including *Touhou Mystia's Izakaya* informed the design brief. No assets, characters, dialogue or code from that game are included.
