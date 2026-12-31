#!/usr/bin/env python3
"""Generate 4-choice Wubi-86 character-splitting quiz cards from wubi86_3500.json.

Distractors are built from visually similar roots, adjacent keys in the same
zone, swapped root order, and wrong recognizer codes -- never random noise.
Private-use glyphs from wubi-lex are rendered as key cap labels so no custom
font is needed in the app.
"""
import json
import random
import re
from pathlib import Path

OUT = Path(__file__).resolve().parent
RNG = random.Random(19830828)
TARGET = 1200

SOURCE = OUT / "wubi86_3500.json"
KEYS = OUT / "keys_86.json"

ZONES = ["GFDSA", "HJKLM", "TREWQ", "YUIOP", "NBVCX"]

# Visually confusable roots: (root, standard key). Swapping within a group
# produces a plausible wrong split rather than an obviously random one.
CONFUSABLE = [
    [("日", "j"), ("目", "h"), ("曰", "j")],
    [("土", "f"), ("士", "f"), ("王", "g")],
    [("大", "d"), ("犬", "d"), ("太", "d")],
    [("人", "w"), ("八", "w"), ("入", "t")],
    [("木", "s"), ("禾", "t"), ("术", "s")],
    [("己", "n"), ("已", "n"), ("巳", "n")],
    [("未", "f"), ("末", "g")],
    [("刀", "v"), ("力", "l")],
    [("冫", "u"), ("氵", "i")],
    [("亻", "w"), ("彳", "t")],
    [("月", "e"), ("用", "e"), ("目", "h")],
    [("厂", "d"), ("广", "y")],
    [("七", "a"), ("匕", "x")],
    [("一", "g"), ("二", "f"), ("三", "d")],
    [("丨", "h"), ("亅", "h"), ("丿", "t"), ("丶", "y"), ("乙", "n"), ("乚", "n")],
    [("口", "k"), ("囗", "l"), ("日", "j")],
    [("田", "l"), ("由", "m"), ("甲", "l")],
    [("贝", "m"), ("见", "m")],
    [("戈", "a"), ("弋", "a")],
    [("十", "f"), ("干", "f"), ("于", "g")],
]

# Common recognizer keys for wrong-identifier distractors.
RECOGNIZER_POOL = ["g", "h", "f", "k", "j", "e", "y", "u", "n", "v", "b"]


def is_pua(ch):
    o = ord(ch)
    return 0xE000 <= o <= 0xF8FF or 0xF0000 <= o <= 0xFFFFD or 0x100000 <= o <= 0x10FFFD


def key_neighbors(key):
    key = key.upper()
    for z in ZONES:
        if key in z:
            i = z.index(key)
            return [z[j].lower() for j in (i - 1, i + 1) if 0 <= j < len(z)]
    return []


def standard_root_map(entries):
    freq = {}
    for e in entries:
        for s in e["steps"]:
            r = s["root"]
            if not is_pua(r) and r != "〇" and len(r) == 1:
                freq.setdefault(r, {})
                freq[r][s["key"]] = freq[r].get(s["key"], 0) + 1
    return {r: max(ks, key=ks.get) for r, ks in freq.items()}


def render_step(s, last_idx, idx, root_map):
    key = s["key"]
    raw = s["root"]
    is_rec = idx == last_idx and is_pua(raw)
    if is_rec:
        return {"text": "末笔识别码", "key": key.upper(), "recognizer": True}
    if is_pua(raw) or raw == "〇":
        return {"text": f"字根 · {key.upper()} 键", "key": key.upper(), "recognizer": False}
    return {"text": raw, "key": key.upper(), "recognizer": False}


def similar_roots(root, root_map):
    for group in CONFUSABLE:
        roots = [r for r, _ in group]
        if root in roots:
            return [(r, k) for r, k in group if r != root]
    return []


def perturb(steps, kind, root_map):
    """Return a mutated list of {text, key, recognizer} or None."""
    out = [dict(s) for s in steps]
    n = len(out)
    plain = [i for i, s in enumerate(out) if not s["recognizer"] and len(s["text"]) == 1]

    if kind == "similar_root" and plain:
        i = RNG.choice(plain)
        cands = similar_roots(out[i]["text"], root_map)
        if not cands:
            return None
        r, k = RNG.choice(cands)
        out[i] = {"text": r, "key": k.upper(), "recognizer": False}
        return out

    if kind == "adjacent_key":
        cands = [(i, nk) for i in range(n) for nk in key_neighbors(out[i]["key"].lower())]
        if not cands:
            return None
        i, nk = RNG.choice(cands)
        if out[i]["recognizer"]:
            out[i] = {"text": "末笔识别码", "key": nk.upper(), "recognizer": True}
        else:
            out[i] = {"text": f"字根 · {nk.upper()} 键", "key": nk.upper(), "recognizer": False}
        return out

    if kind == "wrong_recognizer" and out[-1]["recognizer"]:
        pool = [k for k in RECOGNIZER_POOL if k != out[-1]["key"].lower()]
        nk = RNG.choice(pool)
        out[-1] = {"text": "末笔识别码", "key": nk.upper(), "recognizer": True}
        return out

    if kind == "swap_order" and n >= 2:
        i = RNG.randrange(n - 1)
        out[i], out[i + 1] = out[i + 1], out[i]
        return out

    return None


def signature(steps):
    return "|".join(s["text"] + "@" + s["key"] for s in steps)


def make_options(correct, real_codes, root_map, has_recognizer):
    kinds = ["similar_root", "adjacent_key", "wrong_recognizer", "swap_order"]
    if not has_recognizer:
        kinds.remove("wrong_recognizer")
    RNG.shuffle(kinds)
    distractors = []
    used = {signature(correct)}
    used_keys = {"".join(s["key"].lower() for s in correct)}
    real_key_strings = set(real_codes)
    for kind in kinds:
        for _ in range(12):
            cand = perturb(correct, kind, root_map)
            if not cand:
                break
            sig = signature(cand)
            key_str = "".join(s["key"].lower() for s in cand)
            if sig in used or key_str in used_keys or key_str in real_key_strings:
                continue
            used.add(sig)
            used_keys.add(key_str)
            distractors.append({"steps": cand, "distractorType": kind})
            break
        if len(distractors) == 3:
            break
    if len(distractors) < 3:
        return None
    options = [{"label": "A", "steps": correct, "correct": True}]
    for label, d in zip("BCD", distractors):
        options.append({"label": label, "steps": d["steps"], "correct": False,
                        "distractorType": d["distractorType"]})
    RNG.shuffle(options)
    for i, o in enumerate(options):
        o["label"] = "ABCD"[i]
    return options


def explain(entry, steps):
    parts = [f"{s['text']}（{s['key']}）" for s in steps]
    base = f"取码：{' → '.join(parts)}，全码 {entry['fullCode']}"
    if entry["shortCode"]:
        base += f"，{entry['shortLevel']}级简码 {entry['shortCode']}"
    if any(s["recognizer"] for s in steps):
        base += "；末位为末笔字型交叉识别码"
    return base + "。"


def main():
    data = json.loads(SOURCE.read_text(encoding="utf-8"))
    keys = json.loads(KEYS.read_text(encoding="utf-8"))["keys"]
    root_map = standard_root_map(data["entries"])
    for k in keys:
        root_map[k["keyName"]] = k["key"]

    pool = [e for e in data["entries"]
            if not e["needsReview"]
            and len(e["steps"]) in (3, 4)
            and len(set(s["key"] for s in e["steps"])) > 1
            and "〇" not in e["roots"]]

    # Cover the first 1600 qualified common characters in full, so random
    # picking draws from familiar compound characters (明/和/字/国) rather
    # than only single-root characters at the start of the standard list.
    ordered = pool[:1600]

    cards = []
    for e in ordered:
        last = len(e["steps"]) - 1
        steps = [render_step(s, last, i, root_map) for i, s in enumerate(e["steps"])]
        readable_roots = sum(1 for s in steps if not s["recognizer"] and len(s["text"]) == 1)
        if readable_roots < 2:
            continue
        has_rec = any(s["recognizer"] for s in steps)
        opts = make_options(steps, set(e["codes"]), root_map, has_rec)
        if not opts:
            continue
        cards.append({
            "id": f"Q{len(cards) + 1:03d}",
            "order": e["order"],
            "char": e["char"],
            "fullCode": e["fullCode"],
            "shortCode": e["shortCode"],
            "shortLevel": e["shortLevel"],
            "hasRecognizer": has_rec,
            "options": opts,
            "explain": explain(e, steps),
        })
        if len(cards) >= TARGET:
            break

    out = {
        "meta": {
            "version": "1.0",
            "scheme": "五笔字型86版",
            "cardCount": len(cards),
            "mode": "展品辨认 · 随机出题 · 不计分、不计时、不错题本",
            "note": "私有区字根字形统一渲染为键帽标签，避免依赖 wubi-lex 专用 OTF 字体；干扰项由形近字根、同区邻键、识别码错判与顺序调换生成。",
            "source": "derived from wubi86_3500.json (MIT sources: gopherlib/wubi, aardio/wubi-lex)",
        },
        "cards": cards,
    }
    (OUT / "quiz_cards.json").write_text(
        json.dumps(out, ensure_ascii=False, indent=2), encoding="utf-8"
    )
    print("cards:", len(cards), "with recognizer:", sum(1 for c in cards if c["hasRecognizer"]))
    for c in cards[:6]:
        correct = next(o for o in c["options"] if o["correct"])
        print(c["char"], c["fullCode"], "correct=" + correct["label"],
              ["".join(s["key"] for s in o["steps"]) for o in c["options"]],
              [o.get("distractorType", "") for o in c["options"] if not o["correct"]])


if __name__ == "__main__":
    main()
