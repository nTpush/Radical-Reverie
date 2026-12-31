#!/usr/bin/env python3
"""Build a local, offline 3500-character Wubi-86 learning dataset.

Sources (all MIT-licensed or public standards):
- 通用规范汉字表 一级字 3500 字: yanpqi/caiwubi/chinese.txt (public standard list)
- 86 版编码（含简码/全码）: gopherlib/wubi/dict/dict_86.go (MIT)
- 86 版拆字字根序列 + 25 键口诀 + 一级简码: aardio/wubi-lex (MIT)

Run: python3 build_wubi86_3500.py
"""
import csv
import json
import re
import urllib.request
from pathlib import Path

OUT = Path(__file__).resolve().parent
SOURCES = {
    "chars": "https://cdn.jsdelivr.net/gh/yanpqi/caiwubi@master/chinese.txt",
    "codes": "https://cdn.jsdelivr.net/gh/gopherlib/wubi@master/dict/dict_86.go",
    "roots": "https://cdn.jsdelivr.net/gh/aardio/wubi-lex@master/sepllingData/86.txt",
    "keys": "https://cdn.jsdelivr.net/gh/aardio/wubi-lex@master/lib/wubi/table.aardio",
}
CACHE = {
    "chars": Path("/tmp/chinese.txt"),
    "codes": Path("/tmp/dict_86.go"),
    "roots": Path("/tmp/wb86.txt"),
    "keys": Path("/tmp/table.aardio"),
}


def fetch(name):
    p = CACHE[name]
    if p.exists() and p.stat().st_size > 1000:
        return p.read_text(encoding="utf-8-sig")
    data = urllib.request.urlopen(SOURCES[name], timeout=30).read()
    p.write_bytes(data)
    return data.decode("utf-8-sig")


KEY_ORDER = "GFDSAHJKLMTREWQYUIOPBNVCX"
POSITION = {
    "G": "11", "F": "12", "D": "13", "S": "14", "A": "15",
    "H": "21", "J": "22", "K": "23", "L": "24", "M": "25",
    "T": "31", "R": "32", "E": "33", "W": "34", "Q": "35",
    "Y": "41", "U": "42", "I": "43", "O": "44", "P": "45",
    "N": "51", "B": "52", "V": "53", "C": "54", "X": "55",
}
ZONE = {"1": "横", "2": "竖", "3": "撇", "4": "捺", "5": "折"}
KEY_NAME = {
    "G": "王", "F": "土", "D": "大", "S": "木", "A": "工",
    "H": "目", "J": "日", "K": "口", "L": "田", "M": "山",
    "T": "禾", "R": "白", "E": "月", "W": "人", "Q": "金",
    "Y": "言", "U": "立", "I": "水", "O": "火", "P": "之",
    "N": "已", "B": "子", "V": "女", "C": "又", "X": "纟",
}


def build_keys(src):
    block = re.search(r'self\["86"\]\s*=\s*\{(.*?)\n\}', src, re.S).group(1)
    mnemonics = dict(re.findall(r'^\s*([A-Z])\s*=\s*"([^"]+)"', block, re.M))
    lev = re.search(r'levelOne\["86"\]\s*=\s*\{(.*?)\}', src, re.S).group(1)
    level_one = dict(re.findall(r'([A-Z])="(.)"', lev))
    keys = []
    for k in KEY_ORDER:
        raw = mnemonics[k].strip()
        parts = [x.strip() for x in raw.split(", ")]
        keys.append({
            "key": k.lower(),
            "position": POSITION[k],
            "zone": ZONE[POSITION[k][0]],
            "keyName": KEY_NAME[k],
            "mnemonic": parts[0],
            "extraRoots": parts[1] if len(parts) > 1 else "",
            "levelOneChar": level_one.get(k, ""),
        })
    return keys


def main():
    chars_raw = fetch("chars")
    chars = "".join(dict.fromkeys(c for c in chars_raw if "\u4e00" <= c <= "\u9fff"))[:3500]
    assert len(chars) == 3500

    code_src = fetch("codes")
    codes = dict(re.findall(r'"([^"]+)":\s*"([^"]+)"', code_src))

    roots = {}
    for line in fetch("roots").splitlines():
        if "\t" in line:
            ch, r = line.split("\t", 1)
            roots[ch] = r.strip()

    keys = build_keys(fetch("keys"))
    (OUT / "keys_86.json").write_text(
        json.dumps({"scheme": "五笔字型86版", "keys": keys}, ensure_ascii=False, indent=2),
        encoding="utf-8",
    )

    official_level_one = {v: k for k, v in
                          [(x["key"], x["levelOneChar"]) for x in keys if x["levelOneChar"]]}

    entries = []
    review = []
    for idx, ch in enumerate(chars, 1):
        code_list = [c for c in codes.get(ch, "").split(",") if c]
        # Drop non-standard single-letter tolerance codes that conflict with
        # the official 25 一级简码 (e.g. "王" -> "g", while g is officially "一").
        code_list = [c for c in code_list
                     if len(c) != 1 or official_level_one.get(ch) == c]
        full = max(code_list, key=len) if code_list else ""
        short = min(code_list, key=len) if code_list else ""
        short_level = len(short) if short and len(short) < len(full) else 0
        r = roots.get(ch, "")
        steps = []
        needs_review = False
        if r and full and len(r) == len(full):
            steps = [{"root": g, "key": k, "recognizer": 0xE000 <= ord(g) <= 0xF8FF}
                     for g, k in zip(r, full)]
        elif r or not full:
            needs_review = True
            review.append({"order": idx, "char": ch, "fullCode": full, "roots": r})
        entry = {
            "order": idx,
            "char": ch,
            "codes": code_list,
            "fullCode": full,
            "shortCode": short if short_level else "",
            "shortLevel": short_level,
            "roots": r,
            "steps": steps,
            "needsReview": needs_review,
        }
        entries.append(entry)

    dataset = {
        "meta": {
            "version": "1.0",
            "scheme": "五笔字型86版",
            "charCount": len(entries),
            "charList": "《通用规范汉字表》一级字 3500 字（按规范表顺序，非字频）",
            "reviewCount": len(review),
            "notes": [
                "拆字字根序列中含 95 种私有区字形、共 2931 处，源自 wubi-lex 字根字体；随附 wubi-lex-etymon-v5.otf（SIL OFL 1.1）可显示其中 92 种、2862 处（97.6%），剩余 U+E816(63)/U+E826(5)/U+E82B(1) 需替换为文字标注或自绘图形。",
                "78 条字根数与全码长度不一致，已标记 needsReview=true，建议上线前人工校对或仅展示编码。",
                "已按官方 25 个一级简码过滤开源码表中的单字母容错码冲突（如「王」不再标为 g）。",
            ],
            "sources": SOURCES,
            "licenseNote": "编码与拆字数据取自 MIT 许可开源项目（gopherlib/wubi、aardio/wubi-lex）；汉字表为公开国家规范。商用前请自行复核并保留署名。",
            "fields": {
                "order": "一级字表序号 1-3500", "char": "汉字", "codes": "该字全部有效编码（简码在前）",
                "fullCode": "最长全码", "shortCode": "最短简码（无则空）", "shortLevel": "简码级别 1/2/3，0 表示无简码",
                "roots": "拆字字根序列（含识别码图形字符）", "steps": "逐字根与按键对应，recognizer=true 表示末笔字型识别码",
                "needsReview": "字根数与全码长度不一致或数据缺失，需人工校对",
            },
        },
        "entries": entries,
    }
    (OUT / "wubi86_3500.json").write_text(
        json.dumps(dataset, ensure_ascii=False, indent=2), encoding="utf-8"
    )
    with (OUT / "wubi86_3500.csv").open("w", encoding="utf-8-sig", newline="") as f:
        w = csv.writer(f)
        w.writerow(["序号", "汉字", "全码", "简码", "简码级别", "拆字字根", "逐键对应", "需校对"])
        for e in entries:
            w.writerow([e["order"], e["char"], e["fullCode"], e["shortCode"], e["shortLevel"],
                        e["roots"], "".join(s["key"] for s in e["steps"]), "是" if e["needsReview"] else ""])
    print(f"entries={len(entries)} review={len(review)} keys={len(keys)}")
    print("samples:", [(e["char"], e["fullCode"], e["shortCode"], e["roots"]) for e in (entries[0], entries[999], entries[3499])])


if __name__ == "__main__":
    main()
