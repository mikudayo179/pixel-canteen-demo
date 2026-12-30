"""Check optional story cues and keep the offline acting preview in sync. Stdlib only."""
import argparse
import base64
import json
from pathlib import Path
import sys

ROOT = Path(__file__).resolve().parents[1]
STORY = ROOT / "assets" / "story"
ACTORS = ROOT / "assets" / "characters"
ART = ROOT / "docs" / "character-art"
DATA = ART / "expressions-data.js"


def read(path):
    return json.loads(path.read_text(encoding="utf-8-sig"))


def check(story):
    book = read(ACTORS / "expressions.json")
    cast = read(STORY / "saeki.json")["directory"]
    # The player is never listed as a contact in their own terminal.
    cast["player"] = {"role": "cook"}
    count = 0
    errors = []
    for position, row in enumerate(read(story)["events"], 1):
        ref = f"events[{position-1}] (n={row.get('n', '?')})"
        if "look_at" in row and (row.get("who") != "cook" or not isinstance(row["look_at"], str)
                                 or row["look_at"] not in cast or row["look_at"] == "player"):
            errors.append(f"{ref}  陆闻应看向场景中另一人物的稳定 ID。")
        if "expressions" not in row:
            continue
        labels = row["expressions"]
        if "text" not in row or not isinstance(labels, dict):
            errors.append(f"{ref}  表情应放在含 text 的台词或旁白中，按角色 ID 填写。")
            continue
        for who, key in labels.items():
            if who not in book or who not in cast:
                errors.append(f"{ref}  未登记表情的角色 {who}")
                continue
            speaking = row.get("who") == cast[who]["role"]
            allowed = book[who]["speaker" if speaking else "listener"]
            if not isinstance(key, str) or key.strip() not in allowed:
                errors.append(f"{ref}  {who} / {key}  此处可用 {'、'.join(allowed)}")
            count += 1
    if errors:
        raise ValueError("\n".join(errors))
    return count, book


def preview_view(book, who, outfit):
    """Only published animation data goes into the preview, never draft text."""
    resource = {"player": "luwen", "saeki": "shuichi"}.get(who, who)
    src = ROOT / "assets" / "aseprite" / resource
    cfg = read(src / "config.json")[outfit]
    atlas = read(ACTORS / resource / "atlas.json")[outfit]
    acting = {x["name"]: x for x in read(src / cfg["acting"])} if "acting" in cfg else {}
    if "acting" in cfg and set(acting) != {v for group in book[who].values() for v in group.values()}:
        raise ValueError(f"{who}/{outfit}  请同步表情词表和动作列表。")
    if who == "player":
        poses = {d: (d, "{event}_" + d, "speaking_" + d) for d in cfg["dirs"]}
    elif who == "saeki":
        poses = {prefix + d: (d, prefix + "{event}_" + d, prefix + "speak_" + d)
                 for prefix in ("", "book_") for d in cfg["dirs"]}
    elif who == "lin":
        poses = {"right": ("right", "{event}", "speak")}
    elif who == "tao":
        poses = {"seat": ("left", "{event}", "speak"), "doorway": ("right", "door_{event}", "hello"),
                 "stand": ("left", "stand_{event}", "talk"), "packed": ("left", "pack_{event}", "bye")}
    else:
        poses = {"seat": ("right", "{event}", "speak"), "stand": ("right", "stand_{event}", "chat"),
                 "rain": ("right", "rain_{event}", "greet")}
    clips = []
    for mode, labels in book[who].items():
        for label, event in labels.items():
            variants = {}
            for variant, (facing, pattern, _) in poses.items():
                name = pattern.format(event=event)
                tag = atlas["events"][name]
                clip = atlas["clips"][tag]
                if who == "lin" or variant == "seat":
                    if set(clip["support"]) != {cfg["stool"]["rail"]}:
                        raise ValueError(f"{label}  请检查 {tag} 的坐姿支点。")
                elif variant in ("stand", "rain", "doorway", "packed") and "support" in clip:
                    raise ValueError(f"{label}  请检查 {tag} 的站姿支点。")
                if who == "lin":
                    poster = cfg["distinct_expressions"].get(tag, (len(clip["cells"]) + 1) // 2)
                    loop = mode == "listener"
                else:
                    poster = acting[event]["poster"]
                    loop = acting[event].get("loop", False)
                if clip["loop"] != loop or clip["dir"] != facing or (mode == "speaker" and loop):
                    raise ValueError(f"{label}  请检查 {tag} 的循环和朝向。")
                variants[variant] = animation(clip, poster)
            clips.append(dict(label=label, mode=mode, variants=variants))
    # A draft with no label uses the ordinary dialogue loop.
    clips.append(dict(label="", mode="speaker", variants={
        d: animation(atlas["clips"][atlas["events"][name]], 1) for d, (_, _, name) in poses.items()}))
    return {k: atlas[k] for k in ("cell", "columns", "origin")} | {"clips": clips}


def animation(clip, poster):
    if len(clip["cells"]) != len(clip["ms"]) or not 1 <= poster <= len(clip["cells"]):
        raise ValueError("请核对帧数和代表帧。")
    return dict(cells=clip["cells"], ms=clip["ms"], loop=clip["loop"], poster=clip["cells"][poster-1])


def preview_data(book):
    views = {v: preview_view(book, "player", v) for v in ("side", "home")}
    for guest in ("lin", "jiang", "tao", "saeki"):
        views[guest] = preview_view(book, guest, "side")
    return "// Generated by tools/check_expressions.py --refresh\nconst atlases = " + json.dumps(
        views, ensure_ascii=False, separators=(",", ":")).replace("<", "\\u003c") + ";\n"


def standalone(target, data):
    html = (ART / "expressions.html").read_text(encoding="utf-8")
    html = html.replace('<script src="expressions-data.js"></script>', f"<script>{data}</script>")
    for asset in ("../../assets/bowl.svg", "../../assets/characters/lin/side.png", "../lin/scenes/exit.png",
                  "../../assets/characters/jiang/side.png", "../jiang/scenes/exit.png", "../../assets/characters/tao/side.png",
                  "../../assets/characters/shuichi/side.png", "../../assets/characters/shuichi/ledger.png",
                  "../shuichi/scenes/acting-counter.png",
                  "../../assets/characters/luwen/side.png", "../../assets/characters/luwen/home.png",
                  "../luwen/scenes/acting-bar.png", "../luwen/scenes/acting-door.png", "../luwen/scenes/acting-home.png"):
        if html.count(asset) != 1:
            raise ValueError(f"请核对试演页素材 {asset}")
        kind = "svg+xml" if asset.endswith(".svg") else "png"
        raw = base64.b64encode((ART / asset).read_bytes()).decode("ascii")
        html = html.replace(asset, f"data:image/{kind};base64,{raw}")
    with target.open("x", encoding="utf-8") as out:
        out.write(html)


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--story", type=Path, default=STORY / "tuesday.json")
    parser.add_argument("--refresh", action="store_true", help="Refresh the preview index after an art or label change")
    parser.add_argument("--standalone", type=Path, help="Write a new, self-contained offline HTML file")
    args = parser.parse_args()
    count, book = check(args.story)
    data = preview_data(book)
    if args.refresh:
        DATA.write_text(data, encoding="utf-8", newline="\n")
    elif not DATA.exists() or DATA.read_text(encoding="utf-8") != data:
        raise ValueError("试演目录已过期。请运行 python tools/check_expressions.py --refresh")
    if args.standalone:
        standalone(args.standalone, data)
    print(f"EXPRESSION_CUES_PASS  {count} cues  {args.story.name}")


if __name__ == "__main__":
    try:
        main()
    except (ValueError, OSError, KeyError, TypeError, IndexError) as error:
        print(error, file=sys.stderr)
        sys.exit(1)
