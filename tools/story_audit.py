"""Check story dependencies. Use --write to refresh docs/immersion/flow.md."""
import argparse
from collections import Counter
from itertools import product
import json
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
DOCS = ROOT / "docs/immersion"


def read(name):
    return json.loads((ROOT / "assets" / "story" / (name + ".json")).read_text(encoding="utf-8"))


def visible(row, choices):
    if "requires_choice" in row and choices[row["requires_choice"]] != "B":
        return False
    if "when" in row:
        key, value = row["when"].split(":")
        return choices[key] == value
    return True


def check_supper(rows, version):
    keys = "order salt cache nutrition payment chip parcel window".split()
    sizes = []
    if version in ("supper", "supper_v2"):
        keys.remove("window")
    for values in product(*(["ABC"] * 6 + ["AB"] * (len(keys) - 6))):
        answers = dict(zip(keys, values))
        scene = [x for x in rows if visible(x, answers)]
        actions = [x["act"] for x in scene if "act" in x]
        assert actions.count("unlock") == 1 and actions[-1] == "end", answers
        if version in ("supper", "supper_v2"):
            assert all(row.get("choice") not in ("window", "last_call") for row in scene)
            assert "last_call" not in actions
            assert ("box" in actions) == (answers["parcel"] == "B")
            turns = ["mint", "green", "amber", "red", "violet"]
            expected = [(verb, guest) for guest in turns for verb in
                        ("enter", "seat", "serve", "finish", "credit" if guest == "amber" else "cash", "exit")]
            sequence = [tuple(a.split()[:2]) for a in actions if a.split()[0] in {v for v, _ in expected}]
            assert sequence == expected, (answers, sequence)
            assert "serve mint tofu" in actions and "serve amber egg" in actions
            speaker = None
            seen = set()
            for row in scene:
                act = row.get("act", "")
                if act.startswith("enter "):
                    speaker = act.split()[1]
                elif act.startswith("exit "):
                    speaker = None
                if speaker in ("green", "red"):
                    assert "text" not in row and "choice" not in row
                if "text" in row:
                    assert row["en"] and row.get("who") in (None, "owner", "cook", speaker), row
                if "choice" in row:
                    assert all(o.get("en") for o in row["options"])
                if "mint" not in seen:
                    if row.get("who") == "mint":
                        assert row.get("alias"), row
                    if "陶叔" in row.get("text", ""):
                        assert row.get("who") == "owner", row
                        seen.add("mint")
                for guest, name in (("amber", "江岚"), ("violet", "林澄")):
                    if row.get("who") == guest and guest not in seen:
                        assert row.get("alias"), row
                        if name in row["text"]:
                            seen.add(guest)
                    if act.startswith("serve " + guest):
                        assert row.get("alias") and guest not in seen
            assert seen == {"mint", "amber", "violet"}
            assert actions.index("exit violet") < actions.index("unlock") < actions.index("close_shop")
        if version == "supper_v1":
            invited = answers["window"] == "B"
            assert actions.index("exit mint") < actions.index("enter violet")
            assert ("credit amber" in actions) == invited
            assert ("box" in actions) == (answers["parcel"] == "B")
            assert all("en" in x for x in scene if "text" in x)
            if not invited:
                assert not any("amber" in a.split() for a in actions)
                assert not any(x.get("who") == "amber" or "江岚" in x.get("text", "") for x in scene)
            for guest in (["mint", "amber", "violet"] if invited else ["mint", "violet"]):
                steps = [a.split()[0] for a in actions
                         if a.split()[1:2] == [guest] and a.split()[0] in ("enter", "seat", "serve", "finish", "exit")]
                assert steps == ["enter", "seat", "serve", "finish", "exit"], (guest, answers, steps)
        if not sizes:
            first = next(i for i, x in enumerate(scene) if x.get("act", "").startswith("serve "))
            print("A text / before first serve", sum("text" in x for x in scene),
                  sum("text" in x for x in scene[:first]))
        sizes.append(sum("text" in x for x in scene))
    print(version, len(rows), "events,", min(sizes), "to", max(sizes), "text rows")


def exits(scene):
    if "next" in scene:
        return [{"to": scene["next"]}]
    return scene.get("choices", scene.get("routes", []))


def allowed(edge, flags):
    return all((s.lstrip("!") in flags) != s.startswith("!")
               for s in edge.get("if", "").split(",") if s)


def check_directions(book):
    # Prefix matching happens before filtering optional lines. A stale cue
    # suppresses the entire cast for that page, including unrelated gestures.
    for key, rows in read("story_directions")["pages"].items():
        lines = book[key]["lines"]
        assert len(rows) == len(lines), key
        for index, (line, row) in enumerate(zip(lines, rows)):
            if row is None:
                continue
            gate = ""
            if line.startswith("?"):
                gate, line = line[1:].split("|", 1)
            speaker = line.partition("|")[0] if "|" in line else ""
            assert (gate, speaker) == (row.get("gate", ""), row.get("speaker", "")), (key, index)
            assert line.startswith(row.get("cue", "")), (key, index, line, row)


def check_mainline(book):
    check_directions(book)
    needed = {"cinema": {"movie", "private"}, "agent": {"promised"}, "last": {"sent"},
              "wash": {"private"}, "flat": {"private"}, "plate": {"private"}, "father": {"told"},
              "reader": {"read"}, "return_plate": {"truth"}, "tang": {"truth"}}
    needed.update({"tickets": {"movie"}, "safe_msg": {"safe"}, "water": {"truth"},
                   "close": {"sent", "sold", "kept"}, "rent": {"sold"}, "depot": {"agent"}})
    visited = set()
    counts = Counter()

    def walk(key, flags, path):
        assert key in book and key not in path, (path, key)
        assert needed.get(key, set()) <= flags, (key, flags)
        if book[key].get("night_pause"):
            assert not book[key].get("choices") and not book[key].get("end"), key
        if key == "no_wash":
            assert "private" not in flags
        if key == "safe_msg":
            assert "movie" not in flags
        if key == "refund":
            assert "sent" not in flags
        visited.add(key)
        scene = book[key]
        if "end" in scene:
            counts[scene["end"]] += 1
            return
        options = [edge for edge in exits(scene) if allowed(edge, flags)]
        assert options, (key, flags)
        for edge in options:
            new = {edge["flag"]} if "flag" in edge else set()
            walk(edge["to"], flags | new, path + (key,))
            if "routes" in scene:
                break

    walk("noodles", set(), ())
    assert visited == set(book), set(book) - visited
    assert set(counts) == {"灯火依旧", "没有招牌的交易所", "自己的名字", "最后一晚", "暂歇"}
    print(len(visited), "scenes,", sum(counts.values()), "paths", dict(counts))


def table(book):
    lines = ["# 五章分场与触发核查", "", "[首夜及跨日条件](night.md) · [制作入口](START.md)",
             "", "由 `python tools/story_audit.py --write` 生成。从 noodles 读起。括号为前置，! 表示未设置，＋表示写入。自动出口取首个满足者。地点栏是故事时间，经营时钟独立。",
             "", "|章 · 场名|地点|镜头类别|交互与去向|主动停点|回店话头|", "|---|---|---|---|---|---|"]
    for key, scene in book.items():
        dest = []
        for edge in exits(scene):
            note = "（" + edge["if"] + "）" if "if" in edge else ""
            if "flag" in edge:
                note += "＋" + edge["flag"]
            dest.append(edge["to"] + note)
        label = "、".join(dest) or scene["end"]
        if scene.get("items"):
            label = "查物 ×" + str(len(scene["items"])) + " → " + label
        if scene.get("choices"):
            label = "选择 → " + label
        if key == "boxes":
            label = "已交餐免查，预订或旧档" + label
        if key == "payment":
            label = "已递餐沿用现场决定，未递餐" + label
        fields = [str(scene["chapter"]) + " · " + scene["title"] + " " + key,
                  scene["place"], scene["shot"], label, scene.get("break_after", "仅收店时停" if scene.get("night_pause") else ""), scene.get("counter_note", "")]
        lines.append("|" + "|".join(fields) + "|")
    return "\n".join(lines) + "\n"


if __name__ == "__main__":
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--write", action="store_true")
    args = parser.parse_args()
    if not __debug__:
        parser.error("Run without -O to enable assertions")
    check_supper(read("tuesday")["events"], "tuesday")
    for version in ("supper_v1", "supper_v2", "supper"):
        check_supper(read(version), version)
    data = read("mainline")
    check_mainline(data)
    path = DOCS / "flow.md"
    result = table(data)
    if args.write:
        path.write_text(result, encoding="utf-8")
    elif not path.is_file() or result != path.read_text(encoding="utf-8"):
        parser.error("Refresh flow.md with --write")
