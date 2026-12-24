"""Build the offline acting sheet from exported clips and the in-game cue vocabulary."""
import argparse
import base64
import json
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
OUTPUT = ROOT / "docs" / "chapter-cast"
INDEX = OUTPUT / "preview-data.js"
NAMES = {"han": "韩启明", "wei": "魏师傅", "apprentice_tall": "高个徒弟", "apprentice_short": "小个徒弟"}
BASICS = {"idle": "站立", "walk_right": "走入", "sit": "落座", "wait": "等餐", "speak": "交谈",
          "listen": "听右边", "watch": "看左边", "happy": "满意", "calm": "平静", "rise": "起身",
          "walk_left": "离开", "desk": "工位", "call": "通话"}


def read(name):
    return json.loads((ROOT / "restaurant" / (name + ".json")).read_text(encoding="utf-8-sig"))


def build():
    book = read("expressions")
    data = {}
    for actor, title in NAMES.items():
        atlas = read(actor)["side"]
        clips = []
        groups = book[actor] | {"basic": {v: k for k, v in BASICS.items() if k in atlas["events"]}}
        for group, labels in groups.items():
            for label, event in labels.items():
                clip = atlas["clips"][atlas["events"][event]]
                if len(clip["cells"]) != len(clip["ms"]) or min(clip["ms"]) <= 0:
                    raise ValueError(f"{actor}/{event} 时长有误")
                if group != "basic":
                    if clip["loop"] or set(clip["support"]) != {70 if clip["pose"] == "seat" else 79}:
                        raise ValueError(f"{actor}/{event} 请检查循环和支点")
                clips.append(dict(label=label, group=group, tag=event, frames=clip["cells"], ms=clip["ms"]))
        data[actor] = dict(name=title, cell=atlas["cell"], columns=atlas["columns"], clips=clips,
                           src=f"../../assets/characters/{actor}/side.png")
    body = json.dumps(data, ensure_ascii=False, separators=(",", ":")).replace("<", r"\u003c")
    return "const cast = " + body + ";\n", data


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--refresh", action="store_true")
    parser.add_argument("--standalone", type=Path)
    args = parser.parse_args()
    js, data = build()
    if args.refresh:
        INDEX.write_text(js, encoding="utf-8", newline="\n")
    if not INDEX.exists() or INDEX.read_text(encoding="utf-8") != js:
        raise ValueError("请先运行 python tools/preview_chapter_cast.py --refresh")
    if args.standalone:
        for entry in data.values():
            raw = base64.b64encode((OUTPUT / entry["src"]).read_bytes()).decode("ascii")
            js = js.replace(entry["src"], "data:image/png;base64," + raw)
        html = (OUTPUT / "preview.html").read_text(encoding="utf-8")
        with args.standalone.open("x", encoding="utf-8") as out:
            out.write(html.replace('<script src="preview-data.js"></script>', f"<script>{js}</script>"))
    print("CHAPTER_PREVIEW_PASS", len(data), "actors", sum(len(a["clips"]) for a in data.values()), "clips")


if __name__ == "__main__":
    main()
