"""Read a single map brief or scene without loading the whole script into chat."""
import argparse
import json
from pathlib import Path
import re
import sys

ROOT = Path(__file__).resolve().parents[1]
BRIEFS = ROOT / "docs" / "map-briefs" / "逐图语料"


def data(name):
    return json.loads((ROOT / "assets" / "story" / (name + ".json")).read_text("utf-8-sig"))


def summarize(key, page, chapter, story, lines):
    sheets = (page.get("cast_directions", chapter.get(key, [])),
              page.get("story_directions", story["pages"].get(key, [])))
    tags = []
    for index, sheet in enumerate(sheets):
        if not sheet:
            continue
        if len(sheet) != len(page["lines"]):
            tags.append("演出表行数不符")
        for cue in sheet:
            if not cue:
                continue
            stage = cue["stage"]
            people = story["layouts"].get(stage, {}) if index == 1 else {}
            label = stage + ("(" + ",".join(people) + ")" if people else "")
            if label not in tags:
                tags.append(label)
    exits = [page["next"]] if "next" in page else []
    for action in page.get("choices", []) + page.get("routes", []):
        exits.append(action["to"] + ("[" + action["if"] + "]" if action.get("if") else ""))
    print(f'{key}  {page["title"]}  {page["shot"]}  {" ".join(tags)}  → {", ".join(exits) or "结束"}')
    if page.get("items"):
        print("  查物", "任选顺序" if page.get("free_order") else "依次",
              " / ".join(item["name"] for item in page["items"]))
    if lines:
        for i, text in enumerate(page["lines"]):
            cues = [s[i]["stage"] for s in sheets if i < len(s) and s[i]]
            print(f'  {i:02} {"+".join(cues) or "-"}  {text}')


def main():
    parser = argparse.ArgumentParser(description="按地图编号或分场 ID 查看当前工程的原始分场与演出提示")
    parser.add_argument("key", help="例如 08 或 handoff")
    parser.add_argument("--lines", action="store_true", help="列出过滤前的正文与演出，序号从 0 起")
    args = parser.parse_args()
    book = data("mainline")
    keys = [args.key]
    if args.key.isdecimal():
        path = next(BRIEFS.glob(f"{int(args.key):02}_*.txt"), None)
        if not path:
            parser.error("未找到该编号的逐图语料")
        print(path.relative_to(ROOT))
        keys = []
        for line in path.read_text("utf-8-sig").splitlines():
            if line.startswith("主分场"):
                keys = re.findall(r"[a-z][a-z_0-9]*", line)
            if line.startswith(("相关分场", "本图核对")):
                print(line)
        if not keys:
            print("未列主分场，按本图核对文件查实际入口。")
    chapter, story = data("cast_directions"), data("story_directions")
    for key in keys:
        if key not in book:
            parser.error(f"当前 mainline.json 没有 {key}")
        summarize(key, book[key], chapter, story, args.lines)


if __name__ == "__main__":
    sys.stdout.reconfigure(encoding="utf-8")
    main()
