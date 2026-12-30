"""Small, read-only character briefs from the current game, without opening past sessions."""
import argparse
import re
import sys
from collections import defaultdict
from functools import cache

from map_context import ROOT, data
from preview_chapter_cast import WINDOW, LEDGER, NAMES, NIGHT, STORY, SUPPER, TRIO, read as read_art

read = cache(data)
art = cache(read_art)
CORE = {"luwen": "陆闻", "shuichi": "佐伯修一", "lin": "林澄", "jiang": "江岚", "tao": "陶叔"}
BATCHES = {"chapter_cast": NAMES, "story_cast": STORY, "night_cast": NIGHT, "supper_cast": SUPPER,
           "window_cast": WINDOW, "ledger_cast": LEDGER, "trio": TRIO, "street_people": {"seller": "摊主", "neighbor": "街坊"},
           "diners": {g["id"]: g["name"] for g in read("saeki")["guests"] if g.get("kind") in ("ordinary", "regular")}}
TITLES = CORE.copy()
for batch in BATCHES.values():
    TITLES.update(batch)
ALIASES = {"player": "luwen", "saeki": "shuichi", "修一": "shuichi", "许平": "minato",
           "小许": "minato", "许师傅": "minato", "小徒弟": "apprentice_short", "高个子": "apprentice_tall",
           "提饭的人": "meal_runner", "提饭人": "meal_runner", "末客": "last_rider", "最后一位": "last_rider",
           "卖鱼的": "east_fish", "等人的": "time_buyer", "替工头买两分钟的人": "time_buyer",
           "送鱼师傅": "fish_carrier", "带看的人": "port_guide", "窗口的姑娘": "ticket_clerk",
           "蓝制服": "reader_clerk", "蓝制服验件员": "reader_clerk", "验件的人": "reader_clerk",
           "原分账人": "bookkeeper", "另一位": "claimant", "来客": "advance_guest",
           "送餐人": "courier", "送餐的": "courier", "问价目表的老客": "open_collar",
           "主管": "guarantee_chief", "敞领口的": "open_collar", "市场摊主": "seller", "老搭档": "wei_partner"}
CUE_ID = {"luwen": "player", "shuichi": "saeki"}
# These are search terms only. No actor is assigned from a mention or a seat number.
TERMS = {"蓝衣验件员": "验件的人", "蓝制服验件员": "验件的人", "退垫款的来客": "垫款",
         "问价目表的老客": "老客", "送餐人": "送餐的"}
# ChapterCast arranges these procedurally. StoryCast stores exact marks in the book.
CREW = {
    "terminal": "han", "desk": "han", "door": "apprentice_tall apprentice_short",
    "pair": "apprentice_tall apprentice_short", "takeaway": "apprentice_tall apprentice_short",
    "crew": "apprentice_tall apprentice_short wei", "sides": "apprentice_tall apprentice_short wei",
    "master": "wei", "next_to_owner": "wei", "end_seat": "wei"
}
VOICES = {"魏师傅": "wei", "小徒弟": "apprentice_short", "高个子": "apprentice_tall", "韩启明": "han"}
BOOK = read("mainline")
STAGE = read("story_directions")
LAYERS = (("cast_directions", read("cast_directions"), {k: v.split() for k, v in CREW.items()}),
          ("story_directions", STAGE["pages"], STAGE["layouts"]))


def cues(pages):
    """Match the two Godot aligned() checks before filtering conditional lines."""
    for key in pages:
        page = BOOK[key]
        for field, external, marks in LAYERS:
            rows = page.get(field, external.get(key, []))
            if rows and len(rows) != len(page["lines"]):
                raise ValueError(f"{key} {field} 行数变化，请先对齐原文")
            for i, row in enumerate(rows):
                if row is None:
                    continue
                where = f"{key}[{i}] {field}"
                line = page["lines"][i]
                gate = ""
                if line.startswith("?"):
                    gate, line = line[1:].split("|", 1)
                speaker = line.split("|", 1)[0] if "|" in line else ""
                layout = row["stage"]
                if layout not in marks or gate != row.get("gate", ""):
                    raise ValueError(f"{where} 未登记机位 {layout} 或条件不符")
                if field == "cast_directions":
                    valid = VOICES.get(speaker, "") == row.get("voice", "")
                else:
                    valid = speaker == row.get("speaker", "") and line.startswith(row.get("cue", ""))
                if not valid:
                    raise ValueError(f"{where} 说话人或动作提示不符")
                yield key, i, row, marks[layout]


def lookup(query):
    if query in TITLES:
        return query
    if query in ALIASES:
        return ALIASES[query]
    exact = [k for k, v in TITLES.items() if query == v]
    matches = exact or [k for k, v in TITLES.items() if query in v]
    if len(matches) > 1:
        raise ValueError("请指定身份 " + " / ".join(matches))
    return matches[0] if matches else None


def check():
    for name, tags in art("flashbacks.json").items():
        folder = ROOT / "assets" / "aseprite"
        for path in (folder / name / "past.aseprite", folder / "past" / (name + ".lua"),
                     ROOT / "assets" / "characters" / name / "past.png"):
            if not path.is_file():
                raise ValueError(f"缺少 {path}")
        if missing := tags.keys() - art(f"{name}/atlas.json")["side"]["clips"].keys():
            raise ValueError(f"{name} 回忆版动作缺少原型 {sorted(missing)}")
    for _, sheets, _ in LAYERS:
        if extra := sheets.keys() - BOOK.keys():
            raise ValueError(f"已移除的场次 {sorted(extra)}")
    for name, title in TITLES.items():
        folder = ROOT / "assets" / "aseprite" / name
        if not (folder / "config.json").is_file() or lookup(title) != name:
            raise ValueError(f"核对 {name} 身份或导出配置")
        for view in art(f"{name}/atlas.json"):
            for path in (folder / f"{view}.aseprite", ROOT / "assets" / "characters" / name / f"{view}.png"):
                if not path.is_file():
                    raise ValueError(f"缺少 {path}")
    missing = {p.name for p in (ROOT / "assets" / "characters").iterdir() if p.is_dir()} - TITLES.keys()
    if missing:
        raise ValueError(f"待登记称呼及测试 {sorted(missing)}")
    pages = set()
    count = 0
    for key, i, row, actors in cues(BOOK):
        count += 1
        pages.add(key)
        for actor in actors:
            if ALIASES.get(actor, actor) not in TITLES:
                raise ValueError(f"{key}[{i}] 未登记 {actor}")
        for field in ("enter_from", "settled", "depart", "hold", "sit_first", "steps"):
            if unknown := set(row.get(field, [])) - set(actors):
                raise ValueError(f"{key}[{i}] {field} 人物不在场 {unknown}")
    print(f"CHARACTER_BRIEF_PASS {len(TITLES)} resource sets / {len(pages)} pages / {count} directions")


def scene(key, lines):
    entries = defaultdict(list)
    for _, i, row, marks in cues([key]):
        actors = []
        for actor in marks:
            mark = marks[actor] if isinstance(marks, dict) else []
            pos = ",".join(map(str, mark))
            action = next((row[f][actor] for f in ("gestures", "expressions")
                           if isinstance(row.get(f), dict) and actor in row[f]), "")
            actors.append(actor + (f"({pos})" if pos else "") + ("·" + action if action else ""))
        entries[i].append(row["stage"] + " " + " ".join(actors))
    print(f'{key} 《{BOOK[key]["title"]}》 原文序号从 0 起，坐标按布局，实机另计镜头偏移')
    for i, line in enumerate(BOOK[key]["lines"]):
        if lines or i in entries:
            print(f'{i:02}', " / ".join(entries[i]) or "—", line if lines else "")


def brief(query, pages, labels):
    name = lookup(query)
    if name:
        actor = CUE_ID.get(name, name)
        batch = next((b for b, group in BATCHES.items() if name in group), name)
        atlas = art(f"{name}/atlas.json")
        info = "  ".join(f'{k} {v["cell"][0]}×{v["cell"][1]} {v["count"]}帧/{len(v["clips"])}段'
                         for k, v in atlas.items())
        print(f"{TITLES[name]}  {name}  演出键 {actor}  {info}")
        ref = batch.replace("_", "-")
        if (ROOT / "docs" / "character-art" / (ref + ".md")).is_file():
            print(f"档案 docs/character-art/{ref}.md")
        elif name == "luwen":
            print("档案 docs/LuWen.md · 在家用 home，检查眼白、面颊和说话尾帧，见案例 11、17")
        print(f"源稿 assets/aseprite/{name}/  导出 ./assets/aseprite/export.ps1 -Character {name}")
        if name in art("flashbacks.json"):
            print(f"回忆版 assets/aseprite/{name}/past.aseprite · ./assets/aseprite/export-flashbacks.ps1 · tests/flashbacks.tscn")
        seen = defaultdict(list)
        for key, _, row, marks in cues(pages):
            if actor in marks and row["stage"] not in seen[key]:
                seen[key].append(row["stage"])
        if seen:
            print("演出表", "  ".join(f'{k}({",".join(v)})' for k, v in seen.items()))
        elif batch == "street_people":
            print("街区 assets/maps/world.json，实机检查招手和交接是否被界面挡住，见案例 18")
        elif batch == "diners":
            print("日常轮换 assets/story/saeki.json，按 profile.id 查 counter/daily.gd")
        else:
            print("演出表无匹配。另查首夜、经营、地图或回忆层。")
        words = art("expressions.json").get(actor, {})
        for field, title in (("gestures", "动作"), ("speaker", "说话"), ("listener", "倾听")):
            if words.get(field) and (labels or field == "gestures"):
                print(title, " / ".join(words[field]))
        events = atlas.get("side", {}).get("events", {})
        if "eat" in events:
            print("用餐 先查 check_meal.lua，再看真菜合成、手腕和碗沿、筷尖到口、撤手后收盘。")
        print(f"验收 tests/{batch}.tscn" + (" + tests/continuity.tscn" if seen else ""))
        terms = {TITLES[name], *(alias for alias, value in ALIASES.items() if value == name)}
    else:
        print(query, "未绑定形象。先核对出场与同框人，再选身份和动作。")
        terms = {query, TERMS.get(query, query)}
    hits = [k for k in pages if any(t in line for t in terms for line in BOOK[k]["lines"])]
    if hits:
        print("正文命中，未必入镜", " ".join(hits[:12]), f"等 {len(hits)} 场" if len(hits) > 12 else "")


def cases(numbers):
    text = (ROOT / "docs/character-art/cases.md").read_text("utf-8")
    sections = {}
    for part in re.split(r"(?m)^## ", text)[1:]:
        if match := re.match(r"(\d+)\s", part):
            sections[int(match[1])] = part.strip()
    for number in numbers:
        if number not in sections:
            raise ValueError(f"案例不存在 {number}")
        print(sections[number])


def main():
    parser = argparse.ArgumentParser(description="只读查看当前角色、动作、相关场次与检查入口")
    parser.add_argument("query", nargs="?", help="角色名、别名或素材目录名")
    parser.add_argument("--scene", choices=BOOK.keys(), metavar="场次")
    parser.add_argument("--lines", action="store_true", help="仅展开 --scene 指定的一场正文")
    parser.add_argument("--labels", action="store_true", help="同时列出可用表情")
    parser.add_argument("--case", nargs="+", type=int, help="按编号只读相关案例，如 7 16")
    parser.add_argument("--check", action="store_true", help="核对资源登记和两份主线提示表")
    args = parser.parse_args()
    if args.lines and not args.scene:
        parser.error("--lines 需要 --scene")
    if args.check:
        check()
    if args.query:
        brief(args.query, [args.scene] if args.scene else BOOK, args.labels)
    if args.scene:
        scene(args.scene, args.lines)
    if args.case:
        cases(args.case)
    if not (args.check or args.query or args.scene or args.case):
        print("python tools/character_brief.py 角色名 [--scene 场次 --lines] [--labels] 或 --case 16 或 --check")
        print("新角色从 docs/character-art/start.md 开始，待办见 roster.md。")


if __name__ == "__main__":
    sys.stdout.reconfigure(encoding="utf-8")
    try:
        main()
    except (ValueError, KeyError, OSError) as error:
        sys.exit(str(error))
