"""Compact recipes for the shared side-view rig. Never writes to a source directory in use."""
import argparse
import json
from pathlib import Path
import re
import sys

HERE = Path(__file__).resolve().parent
WORDS = HERE.parents[1] / "assets" / "characters" / "expressions.json"
TIMES = {"speaker": [130, 143, 125, 192, 425], "listener": [173, 158, 92, 320, 660]}
EYES = set("open down taste lift pleased search blink back front".split())
LIPS = set("still quiet say bite short chew grin soft round".split())


def read(path):
    return json.loads(path.read_text("utf-8-sig"))


def require(ok, field):
    if not ok:
        raise ValueError(f"请核对 {field}")


def identifier(value):
    require(re.fullmatch("[a-z][a-z0-9_]*", value), value)
    return value


def face(pattern):
    frames = []
    for beat in pattern.split():
        eyes, lips, *motion = beat.split(",")
        require(eyes in EYES and lips in LIPS and len(motion) <= 3, beat)
        values = [f'"{eyes}"', f'"{lips}"', *(str(int(n)) for n in motion)]
        frames.append("{" + ",".join(values) + "}")
    require(len(frames) == 5 and len(set(frames)) >= 4 and eyes != "blink", pattern)
    return "{" + ",".join(frames) + "}"


def expand(card):
    """One expression name maps to two poses and one dialogue key."""
    actor = identifier(card["id"])
    mode = "visitor" if "visitor" in card else "diner"
    require(("visitor" in card) != ("diner" in card), "visitor / diner")
    required = {"settle", "wait", "talk"}
    if mode == "diner":
        required.add("bite")
    require(required <= card[mode].keys() and all(type(card[mode][k]) in (int, float)
                                                and card[mode][k] > 0 for k in required), mode)
    require(set(card) <= {"id", "palette", "visible_details", "front", "prop_tags", mode,
                          "speaker", "listener", "gestures"}, "角色卡字段")
    palette = [row.split() for row in card["palette"]]
    require([len(row) for row in palette] == [6, 4, 5, 4, 4, 2], "六组配色")
    require(all(re.fullmatch("[0-9a-fA-F]{6}", c) for row in palette for c in row), "十六进制颜色")
    inks = ",\n".join("  {" + ",".join("0x" + c for c in row) + "}" for row in palette)
    spec = {"order": "rows", "span": 12, "distinct_expressions": {},
            "visible_details": card["visible_details"], "prop_tags": card["prop_tags"],
            mode: card[mode], "cues": []}
    if card.get("front"):
        spec["front"] = card["front"]
    labels = {"speaker": {}, "listener": {}, "gestures": {}}
    rows = []
    for label, action in card["gestures"].items():
        require(len(action) in (3, 4), label)
        name, pose, ms, *release = action
        require(pose in ("seat", "stand") and ms and all(type(n) is int and n > 0 for n in ms), label)
        labels["gestures"][label] = identifier(name)
        clip = dict(name=name, pose=pose, ms=ms, preview=True)
        if release:
            require(type(release[0]) is int and 0 < release[0] < len(ms), label)
            clip["release"] = release[0]
        spec["cues"].append(clip)
    for role, ms in TIMES.items():
        for label, (name, pattern) in card[role].items():
            labels[role][label] = identifier(name)
            rows.append(f"  {name}={face(pattern)}")
            spec["distinct_expressions"][name + "_right"] = 4
            for pose, key in (("seat", name), ("stand", "stand_" + name)):
                spec["cues"].append(dict(name=key, pose=pose, ms=ms))
    names = {c["name"] + "_right" for c in spec["cues"]}
    require(len(names) == len(spec["cues"]), "重复的动作键")
    for tags in spec["prop_tags"].values():
        require(set(tags) <= names | {"walk_right", "walk_left", "sit_right", "rise_right", "wait_right"}, "道具动作")
    return {"config.json": {"side": spec}, "labels.json": {actor: labels},
            "palette.lua": 'return dofile("diners/inks.lua")(\n' + inks + "\n)",
            "emotions.lua": "return {\n" + ",\n".join(rows) + "\n}"}


def sample(actor):
    # Only import the compact five-beat format. Never execute source Lua.
    folder = HERE / identifier(actor)
    spec = read(folder / "config.json")["side"]
    words = read(WORDS)[actor]
    palette = (folder / "palette.lua").read_text("utf-8").strip()
    separate = folder / "emotions.lua"
    if separate.is_file():
        lua = separate.read_text("utf-8").strip()
    else:
        source = (folder / "side.lua").read_text("utf-8")
        block = re.search(r"(?ms)^d\.emotions=(\{.*?^\})", source)
        require(block, actor + " 缺少标准 d.emotions 表")
        lua = "return " + block.group(1)
    faces = {}
    for name, beats in re.findall(r"(?m)^  (\w+)=(\{\{.+\}\})", lua):
        faces[name] = " ".join(v.replace('"', "") for v in re.findall(r"\{([^{}]+)\}", beats))
    card = {"id": actor, "palette": [" ".join(re.findall(r"0x(\w+)", row))
                                    for row in palette.splitlines() if "0x" in row]}
    card.update({k: v for k, v in spec.items() if k in ("visible_details", "prop_tags", "front", "diner", "visitor")})
    for role in TIMES:
        card[role] = {label: [key, faces[key]] for label, key in words[role].items()}
    clips = {c["name"]: c for c in spec["cues"]}
    card["gestures"] = {label: [key, c["pose"], c["ms"]] + ([c["release"]] if "release" in c else [])
                        for label, key in words["gestures"].items() for c in [clips[key]]}
    expected = {"config.json": {"side": spec}, "palette.lua": palette,
                "labels.json": {actor: words}, "emotions.lua": lua}
    for path, value in expand(card).items():
        require(expected[path] == value, actor + " 无法无损复用 " + path)
    return card


def main():
    parser = argparse.ArgumentParser(description="提取短表、验证往返或在新目录中展开角色配置")
    task = parser.add_mutually_exclusive_group(required=True)
    task.add_argument("--sample", help="提取兼容角色，如 meal_runner")
    task.add_argument("--check", nargs="+", help="对照已有配置、表情、标签和调色板")
    task.add_argument("--build", type=Path, help="从短表生成配置，身体和特殊动作另画")
    parser.add_argument("--out", type=Path, help="新的短表文件或新的配置目录")
    args = parser.parse_args()
    if args.check:
        for key in args.check:
            sample(key)
        print("ACTOR_CARD_PASS", len(args.check))
    elif args.sample:
        settings = sample(args.sample)
        rows = []
        for key, value in settings.items():
            if key in ("speaker", "listener", "gestures"):
                entries = [json.dumps(name, ensure_ascii=False) + ": " + json.dumps(beat, ensure_ascii=False)
                           for name, beat in value.items()]
                content = "{\n    " + ",\n    ".join(entries) + "\n  }"
            else:
                content = json.dumps(value, ensure_ascii=False)
            rows.append(f'  "{key}": ' + content)
        body = "{\n" + ",\n".join(rows) + "\n}"
        if args.out:
            with args.out.open("x", encoding="utf-8") as out:
                out.write(body + "\n")
        else:
            print(body)
    else:
        if not args.out:
            parser.error("--build 需要 --out 新目录")
        files = expand(read(args.build))
        args.out.mkdir(parents=True, exist_ok=False)
        for name, value in files.items():
            body = value if isinstance(value, str) else json.dumps(value, ensure_ascii=False, indent=2)
            (args.out / name).write_text(body + "\n", encoding="utf-8", newline="\n")
        print("ACTOR_CARD_BUILD", args.out)


if __name__ == "__main__":
    sys.stdout.reconfigure(encoding="utf-8")
    try:
        main()
    except (ValueError, OSError, KeyError, TypeError) as error:
        sys.exit(str(error))
