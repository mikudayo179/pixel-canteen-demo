# Pixel Canteen

**Godot 4.8 · GDScript · Desktop and Web prototype**

![The canteen at dusk](screenshots/00-title.png)

## One ticket, two decisions

The first diner orders egg fried rice and likes spicy food. A plain serving fills the order. Adding chili changes its flavor, raises the quality of this particular recipe and uses stock that might be needed for Mapo Tofu. The player can see the trade-off before committing ingredients.

![The cooking preview showing a chili pairing](screenshots/v3-07-pairing.png)

## Design iteration

The earlier prototype could offer a dish after the pantry ran out. V2 checks open orders against cooked plates and remaining ingredients before admitting another request. It also keeps accepted tickets visible while the player compares ingredients. The kitchen and patience clocks stop together during this decision.

A scripted first-shift replay initially encountered at most one diner at a time. After arrival spacing changed, the same route encountered up to two diners and served nine orders. The replay verifies one path through the game. A first-time player study is still pending.

V3 responds to feedback about repeated walking and crowded order text. Clicking a ticket walks to that diner. One finished dish can light up only one matching ticket. The player still has to collect the plate and choose who receives it. Special diners can send a [small thank-you gift](screenshots/v3-morning.png) the next day.

![A delivery in the V3 browser build](screenshots/v3-delivery.png)

## Development and attribution

The project author defined the restaurant concept, the day and evening structure, the coexistence of gathering and trade, and the requirement to collect finished plates in person. Earlier hands-on tests informed those decisions. OpenAI Codex assisted substantially with programming, balancing, visual implementation, testing, English text and documentation. The project retains its learning scenes. Further author-led experiments are listed separately in [Author lab](Author-lab.md).

## Suggested 60-second capture

| Time | Footage | What to show |
| --- | --- | --- |
| 0–10 s | [Garden](screenshots/v3-01-preparation.png) | Collect an ingredient and choose the dinner menu |
| 10–20 s | First table | Distinguish the order from the optional spicy preference |
| 20–36 s | Wok | Compare the base dish with the chili version, confirm and time the heat |
| 36–48 s | Table | Pick up the plate, walk back and show the actual rating and payment |
| 48–60 s | [Receipt](screenshots/v3-10-first-shift.png) | Cut to closing, show earnings, then the next morning |

This is a draft shot list. The screenshots are real engine and browser captures from automated runs. They come from separate test cases. The browser delivery shows a plain dish. No video or public release is included.
