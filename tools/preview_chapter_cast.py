"""Build the offline acting sheet from exported clips and the in-game cue vocabulary."""
import argparse
import base64
import json
import re
import subprocess
import tempfile
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
OUTPUT = ROOT / "docs" / "chapter-cast"
INDEX = OUTPUT / "preview-data.js"
NAMES = {"han": "韩启明", "wei": "魏师傅", "apprentice_tall": "高个徒弟", "apprentice_short": "小个徒弟"}
BASICS = {"idle": "站立", "walk_right": "走入", "sit": "落座", "wait": "等餐", "speak": "交谈",
          "listen": "听右边", "watch": "看左边", "happy": "满意", "calm": "平静", "rise": "起身",
          "walk_left": "离开", "desk": "工位", "call": "通话"}


def read(name):
    return json.loads((ROOT / "assets" / "characters" / name).read_text(encoding="utf-8-sig"))


STORY = {"minato": "佐伯湊", "mei": "梅姐", "qiu": "邱文海", "ahe": "阿禾",
         "minato_child": "小湊", "luwen_child": "童年陆闻"}


TRIO = {"luoxiao": "罗骁", "jiyuan": "纪原", "m08": "M-08"}


NIGHT = {"fan_four": "老四", "fan_box": "不吃葱的熟客", "fan_roll": "卷袖球迷",
         "fan_cap": "针织帽球迷", "wei_partner": "魏师傅的老搭档"}


SUPPER = {"open_collar": "敞领口的同伴", "meal_runner": "六点一刻提饭的人", "guarantee_chief": "担保部主管",
          "frozen_vendor": "卖冻肉的", "last_rider": "等车的最后一位食客"}


WINDOW = {"east_fish": "东口卖鱼人", "time_buyer": "替工头订时间的人", "fish_carrier": "送活鱼的师傅",
          "port_guide": "旧港带看人", "ticket_clerk": "影院售票姑娘"}
LEDGER = {"reader_clerk": "蓝衣验件员", "bookkeeper": "旧经手人", "claimant": "另一位申请人",
          "advance_guest": "退垫款的来客", "courier": "送餐员"}


def build(story=False, trio=False, night=False, supper=False, ledger=False, window=False):
    book = read("expressions.json")
    data = {}
    names = WINDOW if window else LEDGER if ledger else SUPPER if supper else NIGHT if night else TRIO if trio else STORY if story else NAMES
    story = story or trio or night or supper or ledger or window
    for actor, title in names.items():
        atlas = read(f"{actor}/atlas.json")["side"]
        clips = []
        basics = BASICS.copy()
        if actor in WINDOW or actor in ("m08", "frozen_vendor", "guarantee_chief", "reader_clerk", "claimant", "courier"):
            basics["wait"] = "等候"
            if {"eat", "warm", "happy", "calm"} & atlas["events"].keys():
                raise ValueError(f"{actor} 不参与餐饮和评价")
        if story:
            basics.pop("call")
            basics.update(fold="折凳", hook="勾指", bench="矮凳", haul="背带", haul_walk="背带行走")
        groups = book[actor] | {"basic": {v: k for k, v in basics.items() if k in atlas["events"]}}
        for group, labels in groups.items():
            for label, event in labels.items():
                variants = [event]
                if story and group in ("speaker", "listener"):
                    variants.extend(f"{pose}_{event}" for pose in ("stand", "desk", "haul")
                                    if f"{pose}_{event}" in atlas["events"])
                for key in variants:
                    clip = atlas["clips"][atlas["events"][key]]
                    if len(clip["cells"]) != len(clip["ms"]) or min(clip["ms"]) <= 0:
                        raise ValueError(f"{actor}/{key} 时长有误")
                    if group != "basic":
                        if clip["loop"]:
                            raise ValueError(f"{actor}/{key} 请检查循环")
                        if actor in ("ahe", "minato_child", "luwen_child"):
                            if clip["pose"] not in ("stand", "bench"):
                                raise ValueError(f"{actor}/{key} 儿童支点有误")
                        elif set(clip["support"]) != {70 if clip["pose"] == "seat" else 79}:
                            raise ValueError(f"{actor}/{key} 请检查支点")
                    entry = dict(label=label, group=group, tag=key, frames=clip["cells"], ms=clip["ms"])
                    if story:
                        entry.update(base=event, pose=clip.get("pose", ""))
                    clips.append(entry)
        if story:
            expected = set(atlas["events"]) - {"warm", "eat"}
            if {clip["tag"] for clip in clips} != expected:
                raise ValueError(f"{actor} 有未登记的动作，请更新标签或基础动作列表")
        data[actor] = dict(name=title, cell=atlas["cell"], columns=atlas["columns"], clips=clips,
                           src=f"../../assets/characters/{actor}/side.png")
    body = json.dumps(data, ensure_ascii=False, separators=(",", ":")).replace("<", r"\u003c")
    return "const cast = " + body + ";\n", data


def record(frames, output):
    """Export only takes named by the page. Keep old GIFs until all inputs pass."""
    html = (output / "preview.html").read_text("utf-8")
    takes = sorted(set(re.findall(r'"([a-z0-9_-]+)\.gif"', html)))
    if not takes:
        raise ValueError("试演页没有登记 GIF")
    with tempfile.TemporaryDirectory() as tmp:
        for take in takes:
            files = sorted(p.name for p in frames.glob(f"{take}-[0-9][0-9][0-9].png"))
            if len(files) < 2 or files != [f"{take}-{i:03}.png" for i in range(len(files))]:
                raise ValueError(f"{take} 缺帧，请用空目录重新录制")
            subprocess.run(["ffmpeg", "-nostdin", "-hide_banner", "-loglevel", "error",
                            "-framerate", "30", "-i", str(frames / f"{take}-%03d.png"),
                            "-filter_complex", "fps=15,split[a][b];[a]palettegen[p];[b][p]paletteuse=dither=none",
                            "-loop", "0", str(Path(tmp) / f"{take}.gif")], check=True)
        for film in Path(tmp).glob("*.gif"):
            (output / film.name).write_bytes(film.read_bytes())
    print("CAST_RECORD_PASS", len(takes), "takes")


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--refresh", action="store_true")
    parser.add_argument("--standalone", type=Path)
    parser.add_argument("--record", type=Path, help="用 Godot 30 Hz 的 --steps 目录更新试演页中的实录")
    group = parser.add_mutually_exclusive_group()
    group.add_argument("--story", action="store_true")
    group.add_argument("--trio", action="store_true")
    group.add_argument("--night", action="store_true")
    group.add_argument("--supper", action="store_true")
    group.add_argument("--window", action="store_true")
    group.add_argument("--ledger", action="store_true")
    args = parser.parse_args()
    output = ROOT / "docs" / "story-cast" if args.story else OUTPUT
    if args.trio:
        output = ROOT / "docs" / "trio"
    if args.supper:
        output = ROOT / "docs" / "supper-cast"
    if args.night:
        output = ROOT / "docs" / "night-cast"
    if args.window:
        output = ROOT / "docs" / "window-cast"
    elif args.ledger:
        output = ROOT / "docs" / "ledger-cast"
    index = output / INDEX.name
    js, data = build(args.story, args.trio, args.night, args.supper, args.ledger, args.window)
    if args.refresh:
        index.write_text(js, encoding="utf-8", newline="\n")
    if not index.exists() or index.read_text(encoding="utf-8") != js:
        flag = " --window" if args.window else " --ledger" if args.ledger else " --supper" if args.supper else " --night" if args.night else " --trio" if args.trio else " --story" if args.story else ""
        raise ValueError(f"请先运行 python tools/preview_chapter_cast.py{flag} --refresh")
    if args.record:
        record(args.record, output)
    if args.standalone:
        for entry in data.values():
            raw = base64.b64encode((output / entry["src"]).read_bytes()).decode("ascii")
            js = js.replace(entry["src"], "data:image/png;base64," + raw)
        html = (output / "preview.html").read_text(encoding="utf-8")
        if args.story or args.trio or args.night or args.supper or args.ledger or args.window:
            for film in output.glob("*.gif"):
                if f'"{film.name}"' in html:
                    raw = base64.b64encode(film.read_bytes()).decode("ascii")
                    html = html.replace(f'"{film.name}"', f'"data:image/gif;base64,{raw}"')
        with args.standalone.open("x", encoding="utf-8") as out:
            out.write(html.replace('<script src="preview-data.js"></script>', f"<script>{js}</script>"))
    print("CHAPTER_PREVIEW_PASS", len(data), "actors", sum(len(a["clips"]) for a in data.values()), "clips")


if __name__ == "__main__":
    main()
