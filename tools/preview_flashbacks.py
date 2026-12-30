"""Compare time-specific cels with today's actor on the same animation clock."""
import argparse
import base64
import json
from pathlib import Path
from preview_chapter_cast import ROOT, record

OUT = ROOT / "docs/flashbacks"
NAMES = {"luwen": "陆闻", "shuichi": "佐伯修一", "minato": "佐伯湊", "mei": "梅姐", "han": "韩启明"}


def main():
    parser = argparse.ArgumentParser()
    parser.add_argument("--record", type=Path)
    parser.add_argument("--standalone", type=Path)
    args = parser.parse_args()
    if args.record:
        record(args.record, OUT)
    offsets = json.loads((ROOT / "assets/characters/flashbacks.json").read_text("utf-8"))
    actors = {}
    for key, name in NAMES.items():
        sheet = json.loads((ROOT / f"assets/characters/{key}/atlas.json").read_text("utf-8"))["side"]
        tags = {}
        for tag, first in sorted(offsets[key].items(), key=lambda p: p[1]):
            clip = sheet["clips"][tag]
            tags[tag] = [first, clip["cells"], clip["ms"]]
        actors[key] = dict(name=name, cols=sheet["columns"], size=sheet["cell"], tags=tags,
                           images=[f"../../assets/characters/{key}/{v}.png" for v in ("past", "side")])
    js = "const cast=" + json.dumps(actors, ensure_ascii=False, separators=(",", ":")) + ";\n"
    if args.standalone:
        page = (OUT / "preview.html").read_text("utf-8").replace('<script src="cast.js"></script>', f"<script>{js}</script>")
        for actor in actors.values():
            for url in actor["images"]:
                page = page.replace(url, "data:image/png;base64," + base64.b64encode((OUT / url).read_bytes()).decode())
        for path in OUT.glob("*.gif"):
            page = page.replace(path.name, "data:image/gif;base64," + base64.b64encode(path.read_bytes()).decode())
        args.standalone.write_text(page, encoding="utf-8")
    else:
        (OUT / "cast.js").write_text(js, encoding="utf-8", newline="\n")
    print("FLASHBACK_PREVIEW_PASS", len(actors), sum(len(v["tags"]) for v in actors.values()))


if __name__ == "__main__":
    main()
