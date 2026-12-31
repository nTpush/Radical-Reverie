#!/usr/bin/env python3
"""Parse submitted copywriting into content.json and report issues."""
import json
import re
from pathlib import Path

BASE = Path(__file__).resolve().parent
ROOT = BASE.parent
HTML = ROOT / "五笔文案问卷.html"
RAW = BASE / "content_submitted.md"
OUT = BASE.parent / "content.json"

# 1. Load task catalog from the generated worksheet
html = HTML.read_text(encoding="utf-8")
catalog = json.loads(re.search(
    r'<script id="task-data" type="application/json">(.*?)</script>', html, re.S
).group(1))
lookup = {}
for m in catalog["modules"]:
    for it in m["items"]:
        lookup[(m["title"], it["title"])] = (m["id"], it["id"], it)

# 2. Parse submitted markdown
lines = RAW.read_text(encoding="utf-8").splitlines()
parsed = []  # (module_title, item_title, text)
mod = None
item = None
buf = []
for line in lines:
    if line.startswith("## "):
        if item is not None:
            parsed.append((mod, item, "\n".join(buf).strip()))
            item, buf = None, []
        mod = line[3:].strip()
    elif line.startswith("### "):
        if item is not None:
            parsed.append((mod, item, "\n".join(buf).strip()))
        item = line[4:].strip()
        buf = []
    elif item is not None and line.strip():
        buf.append(line.strip())
if item is not None:
    parsed.append((mod, item, "\n".join(buf).strip()))

print("parsed items:", len(parsed))

# 3. Map to catalog ids
entries = {}
unmatched = []
for mod, title, text in parsed:
    key = (mod, title)
    if key not in lookup:
        unmatched.append(key)
        continue
    mid, iid, spec = lookup[key]
    entries[iid] = {"id": iid, "title": title, "text": text, "min": spec["min"], "max": spec["max"]}
print("unmatched:", unmatched)

# 4. Targeted corrections for clear factual errors
revisions = []
if "m2_x" in entries and "又字像伸出的手" in entries["m2_x"]["text"]:
    old = entries["m2_x"]["text"]
    entries["m2_c"] = {
        "id": "m2_c",
        "title": "C 键 · 又（折区 54）",
        "text": old,
        "min": 15, "max": 35,
    }
    entries["m2_x"] = {
        "id": "m2_x",
        "title": "X 键 · 纟（折区 55）",
        "text": "纟旁像一缕细丝，母、弓和匕也归在这一格。把折区几句连着念，念顺了，手指才落到键上。",
        "min": 15, "max": 35,
    }
    entries["m2_c"]["_revised"] = "原写在 X 键下，按「又巴马，丢矢矣」移回 C 键并补齐条目"
    entries["m2_x"]["_revised"] = "原误写为 C 键「又巴马」口诀，按 86 版「纟母无心弓和匕，幼无力」重写"
    revisions.append("m2_c / m2_x")
if "m5_UCDOS" in entries and r"C:\\>" in entries["m5_UCDOS"]["text"]:
    entries["m5_UCDOS"]["text"] = entries["m5_UCDOS"]["text"].replace(r"C:\\>", r"C:\>")
    entries["m5_UCDOS"]["_revised"] = "修正 Markdown 转义残留 C:\\\\> → C:\\>"
    revisions.append("m5_UCDOS")

# 5. Reassemble in catalog order, keeping 25 keys in standard 51-55 order
modules_out = []
missing = []
for m in catalog["modules"]:
    items_out = []
    for it in m["items"]:
        if it["id"] not in entries:
            missing.append(it["id"])
            continue
        e = dict(entries[it["id"]])
        e.pop("min", None)
        e.pop("max", None)
        items_out.append(e)
    if m["id"] == "m2":
        # Sort 25 keys by zone-position 11..55 (fix the swapped B/N order in keys_86.json)
        def key_pos(e):
            mpos = re.search(r"(\d{2})）", e["title"])
            return mpos.group(1) if mpos else "99"
        items_out.sort(key=key_pos)
    modules_out.append({"id": m["id"], "title": m["title"], "items": items_out})

content = {
    "meta": {
        "title": "五笔纪念 App · 文案内容包",
        "scheme": "五笔字型 86 版",
        "status": "用户供稿 · 已审校落盘",
        "itemCount": sum(len(m["items"]) for m in modules_out),
        "missing": missing,
        "revisions": revisions,
        "notes": [
            "二十五键按 86 版标准键序排列（横 11-15、竖 21-25、撇 31-35、捺 41-45、折 51-55）。",
            "年代记、老物件卡史料按已核实口径，出处短注随文附载。",
            "纯本地随包内置 content.json 即可；致谢与许可另见 THIRD_PARTY_NOTICES.txt、OFL-1.1.txt。",
        ],
    },
    "modules": modules_out,
}
OUT.write_text(json.dumps(content, ensure_ascii=False, indent=2), encoding="utf-8")

# 6. Report
print("written:", OUT, OUT.stat().st_size, "bytes")
print("missing:", missing)
print("revisions:", revisions)
print("--- length check (outside min-max) ---")
for m in modules_out:
    for e in m["items"]:
        spec = lookup[(next(x["title"] for x in catalog["modules"] if x["id"] == m["id"]), e["title"])][2] \
            if (next(x["title"] for x in catalog["modules"] if x["id"] == m["id"]), e["title"]) in lookup else None
        if spec:
            n = len(re.sub(r"\s", "", e["text"]))
            if n < spec["min"] or n > spec["max"]:
                print("  %s %s: %d chars (target %d-%d)" % (e["id"], e["title"], n, spec["min"], spec["max"]))
