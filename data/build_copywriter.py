#!/usr/bin/env python3
"""Generate a fully local, offline copywriting worksheet for the Wubi memorial iOS app."""
import json
from pathlib import Path

BASE = Path(__file__).resolve().parent
OUT = BASE.parent / "五笔文案问卷.html"

keys = json.loads((BASE / "keys_86.json").read_text(encoding="utf-8"))["keys"]
entries = json.loads((BASE / "wubi86_3500.json").read_text(encoding="utf-8"))["entries"]
by_char = {e["char"]: e for e in entries}

UNCOVERED_PUA = {0xE816, 0xE826, 0xE82B}
ZONE_COLOR = {"横": "#B65C4A", "竖": "#4C7A6B", "撇": "#C29A4B", "捺": "#6B7FA3", "折": "#7E6B96"}


def is_pua(ch):
    o = ord(ch)
    return 0xE000 <= o <= 0xF8FF or 0xF0000 <= o <= 0xFFFFD


def readable_steps(entry):
    """Turn raw roots/steps into human-readable facts for prompts."""
    parts = []
    for s in entry["steps"]:
        r = s["root"]
        k = s["key"]
        if ord(r) in UNCOVERED_PUA:
            parts.append("末笔字型识别码（%s 键）" % k.upper())
        elif is_pua(r):
            parts.append("字根图形「%s 键」" % k.upper())
        else:
            parts.append("「%s」→ %s" % (r, k.upper()))
    return " → ".join(parts)


def prompt_for(title, facts, target, extra=""):
    return (
        "【写作对象】%s\n"
        "【已知事实】%s\n"
        "【语气与限制】这是「主打纪念 / 回忆」的纯本地 iOS App，气质是 1983 年那盒纸面字根卡片。"
        "用自撰白话写 %s；写一个当年的人会认出的具体细节或身体记忆，不写「划时代」「里程碑」「重大意义」等展馆腔，"
        "不堆参数，不用「王码」商标或官方口吻，不出现测速 / 正确率 / 闯关 / 背词等考核语。\n"
        "【输出】只给正文，不加引号、标题、解释或字数说明。%s"
    ) % (title, facts, target, extra)


modules = []

# ---------- M1 封面与开机 ----------
m1 = {
    "id": "m1",
    "title": "封面与开机",
    "subtitle": "定气氛的三句话，越短越有分量",
    "targetTotal": "30–50 字（主标题与副题）",
    "prompt": prompt_for(
        "整款 App 的封面与开机文案",
        "核心隐喻是一盒 1983 年的字根卡片；对象不是想学五笔的人，而是曾经会五笔、现在多半已经不用了的人；"
        "打开它不是为了变快，是为了被击中一下。",
        "30–50 字",
        "整体语气要像一句旧物上的题签，不要像产品 Slogan。",
    ),
    "items": [
        {
            "id": "m1_cover",
            "title": "封面主标题 + 副题",
            "min": 20,
            "max": 50,
            "hint": "可参考的锚点：「一地在要工」、1983、字根卡片。给两行：一行主标题，一行副题。",
            "prompt": prompt_for(
                "封面主标题与副题（两行）",
                "核心隐喻是一盒 1983 年的字根卡片；对象曾是五笔用户，如今多半不用了；"
                "可呼应 25 句口诀里的「一地在要工」。",
                "共 20–50 字，主标题不超过 10 字",
                "两行之间换行即可，不要加「主标题：」标签。",
            ),
        },
        {
            "id": "m1_open",
            "title": "「翻开」按钮旁的一句引导",
            "min": 10,
            "max": 25,
            "hint": "全 App 只留这一个动作，不要写「开始学习」「立即体验」。",
            "prompt": prompt_for(
                "「翻开」按钮旁的一句引导语",
                "用户即将打开 25 键字根墙；全 App 唯一的主动作词是「翻开」，没有进度条、没有「开始学习」。",
                "10–25 字",
            ),
        },
        {
            "id": "m1_boot",
            "title": "开机仪式的一行提示语",
            "min": 10,
            "max": 25,
            "hint": "冷启动 2–3 秒的 DOS 自检 / 卡片盒翻开动作，可跳过。",
            "prompt": prompt_for(
                "开机仪式的一行提示语",
                "冷启动有 2–3 秒的 DOS 自检或卡片盒翻开动作，右上角有「跳过」。",
                "10–25 字",
                "像当年机器自检时的一行短句，克制、不煽情。",
            ),
        },
    ],
}
modules.append(m1)

# ---------- M2 25 键字根卡 ----------
m2 = {
    "id": "m2",
    "title": "25 键字根卡 · 一句当年怎么记它",
    "subtitle": "每键一句记忆札记，口诀已由数据提供，只需写「人怎么记住它」",
    "targetTotal": "每条 20–30 字 × 25 条 ≈ 500–750 字",
    "prompt": prompt_for(
        "25 键字根卡的统一记忆札记口径",
        "86 版 25 键按横竖撇捺折五区排布，标 11–55 区位号；每键正面是口诀、字根、键名字、一级简码，"
        "背面这一句写「当年怎么把它记住」。",
        "每键 20–30 字",
        "25 条要同一副笔迹：或谐音、或手写卡片、或键帽磨白、或课堂齐背，别每条都换比喻。",
    ),
    "items": [],
}
for k in sorted(keys, key=lambda x: x["position"]):
    z = k["zone"]
    m2["items"].append(
        {
            "id": "m2_" + k["key"],
            "title": "%s 键 · %s（%s区 %s）" % (k["key"].upper(), k["keyName"], z, k["position"]),
            "min": 15,
            "max": 35,
            "badge": k["key"].upper(),
            "color": ZONE_COLOR.get(z, "#8a8072"),
            "hint": "口诀「%s」｜一级简码「%s」" % (k["mnemonic"], k["levelOneChar"]),
            "prompt": prompt_for(
                "%s 键（区位 %s，%s区，键名字「%s」）的背面记忆札记" % (k["key"].upper(), k["position"], z, k["keyName"]),
                "86 版口诀「%s」；键名字「%s」；一级简码「%s」。"
                % (k["mnemonic"], k["keyName"], k["levelOneChar"]),
                "20–30 字",
                "写当年的人怎么记住这一键，可以带一句口诀里的谐音或画面，但不要重复抄整句口诀。",
            ),
        }
    )
modules.append(m2)

# ---------- M3 拆字陈列 ----------
DISPLAY_CHARS = list("明理和字国我林炎从众品森晶磊想时键盘文华章书写念记忆春秋水木")
m3 = {
    "id": "m3",
    "title": "拆字陈列 · 一个字，一段当年",
    "subtitle": "30 个精选字，每字一张展品说明牌；拆字步骤由数据给出，只写那段当年语境",
    "targetTotal": "每条 40–60 字 × 30 条 ≈ 1500–2400 字",
    "prompt": prompt_for(
        "「一个字，一段当年」精选字说明牌",
        "每张卡先展示大字、字根依次亮起、对应键帽、全码与简码、识别码可读标注，最后是一小段当年语境的文字。"
        "不是教程，是展品说明牌：告诉人「这个字，当年是这么被拆开的」。",
        "每字 40–60 字",
        "一句讲怎么记它，一句讲当年在哪儿见过它（表格、口诀、试卷、屏幕、老师）；不要写成「请跟我练习」。",
    ),
    "items": [],
}
for c in DISPLAY_CHARS:
    e = by_char[c]
    if e["needsReview"] or any(ord(r) in UNCOVERED_PUA for r in e["roots"]):
        continue
    code_info = "全码 %s" % e["fullCode"]
    if e["shortCode"]:
        code_info += "，%s 级简码 %s" % (e["shortLevel"], e["shortCode"])
    m3["items"].append(
        {
            "id": "m3_" + c,
            "title": "「%s」" % c,
            "min": 35,
            "max": 70,
            "badge": c,
            "hint": "%s｜拆字：%s" % (code_info, readable_steps(e)),
            "prompt": prompt_for(
                "「%s」的展品说明牌文案" % c,
                "%s；拆字顺序：%s。"
                % (code_info, readable_steps(e)),
                "40–60 字",
                "两句话：第一句说这个字为什么这么拆、当年怎么记住它；第二句给一个 80–90 年代的具体使用场景。"
                "不要复述编码规则本身，不要出练习题。",
            ),
        }
    )
modules.append(m3)

# ---------- M4 年代记时间线 ----------
TIMELINE = [
    ("1978", "十二万张卡片", "在南阳开始研究，手工分解汉字卡片，把字根不断归并。", "据王永民研究历程公开资料"),
    ("1982", "从 62 键压到 25 键", "字根方案多轮压缩，最终收拢到 25 键、五区五笔。", "据五笔字型技术史料"),
    ("1983-08-28", "郑州通过鉴定", "在郑州通过河南省科委组织的鉴定，现场输入速度每分钟一百多字。注意不是南阳鉴定。", "据河南省科委鉴定记载"),
    ("1983-09-27", "《光明日报》头版", "头版刊发报道《一项具有世界先进水平的计算机汉字输入技术——二十六键五笔字型汉字编码方案研制成功》。只核事实，不摘编原文。", "据《光明日报》1983-09-27"),
    ("1984-08", "联合国演示", "赴联合国演示汉字输入，公开资料速度口径有「一百多字」与「120 字」两种，统一写「每分钟一百多字」。", "据公开报道"),
    ("1984", "CCDOS 与中文显示", "严援朝在长城机上完成 CCDOS，汉字第一次能在微机上显示出来，五笔有了落地屏幕。", "据《计算机世界》大事记"),
    ("1986", "86 版定稿", "本 App 采用的编码版本定稿，此后数十年成为最通行的一版。", "据五笔字型版本沿革"),
    ("1989", "WPS 1.0", "求伯君写出第一款中文字处理软件；当年电脑培训班两门主课就是「五笔字型 + WPS」。", "据 WPS 官方历程"),
    ("1991", "智能 ABC", "因为五笔「强背字根、入门难」，拼音类输入法有了位置，两条路并行。", "据输入法发展史"),
    ("1998", "98 版与新世纪版", "86 版之后陆续推出 98 版与新世纪版，老用户偶尔会对不上当年背的拆法。", "据五笔字型版本沿革"),
    ("2003", "「当代毕昇」纪念邮票", "中国邮政发行《当代毕昇——王永民》纪念邮票。只作客观史实提及，不使用邮票图。", "据中国邮政邮票目录"),
    ("2008", "国家技术发明二等奖", "2008 年 1 月颁发的是「2007 年度国家技术发明二等奖」，证书号 2007-F-220-2-01-R01。别写成 2008 年度或一等奖。", "据国家科学技术奖励公示"),
]
m4 = {
    "id": "m4",
    "title": "年代记 · 十二条时间线",
    "subtitle": "年份与出处已核好，每条只用两句自撰白话；事实不受版权保护，但绝不抄报道原文",
    "targetTotal": "每条 50–70 字 × 12 条 ≈ 600–850 字",
    "prompt": prompt_for(
        "年代记时间线的统一写法",
        "纵向时间轴，年份作锚点；每条固定四栏：年份 · 标题 · 两句自撰白话 · 出处短注（如「据《光明日报》1983-09-27」）。"
        "公共史料与个人年表共用同一条轴，用户会把自己「哪一年学会」叠在上面。",
        "每节点 50–70 字（含出处短注）",
        "史实已核实，只自己写白话，不摘编原报道、不用「划时代」「里程碑」；出处短注统一以「据……」开头放在句末括号内。",
    ),
    "items": [],
}
for yr, title, fact, src in TIMELINE:
    m4["items"].append(
        {
            "id": "m4_" + yr,
            "title": "%s · %s" % (yr, title),
            "min": 40,
            "max": 85,
            "badge": yr[:4],
            "hint": "出处：%s" % src,
            "prompt": prompt_for(
                "时间线节点「%s · %s」" % (yr, title),
                "%s。出处短注：%s。" % (fact, src),
                "50–70 字（含出处短注）",
                "两句自撰白话 + 句末「（%s）」。不要照抄报道标题以外的任何原文。"
                % src,
            ),
        }
    )
modules.append(m4)

# ---------- M5 老物件卡 ----------
ARTIFACTS = [
    ("字根表贴纸", "1983—", True, "桌上摸得着", "压在键盘上沿、边角卷起来的那张纸", "低头瞄一眼比翻书快；敲不出来的字找它"),
    ("机械键盘", "80—90 年代", True, "桌上摸得着", "键帽磨白，敲起来整间办公室都听得见", "指法、键位、手指头记住的位置"),
    ("3.5 寸软盘", "90 年代", True, "桌上摸得着", "1.44 MB，装字根表、练习程序和作业", "「软盘别折」「写入保护拨片」"),
    ("CCDOS 绿屏", "1983—", True, "屏幕里的", "严援朝在长城机上做的中文系统，汉字第一次能显示", "C:\\> 之后终于能打出汉字"),
    ("WPS 1.0", "1989", True, "屏幕里的", "求伯君写的第一款中文字处理软件；培训班两门主课是「五笔 + WPS」", "存盘、排版、打印前的那一遍校对"),
    ("金山打字通", "90 年代末起", True, "屏幕里的", "字根闯关、拆码提示、测速，无数人的五笔启蒙", "屏幕下方跳动的字与敲键声"),
    ("5.25 寸大软盘", "80 年代", False, "桌上摸得着", "更老一代，要套纸套、别摸磁面", "插进驱动器时的咔哒声"),
    ("针式打印机与连续打印纸", "90 年代", False, "桌上摸得着", "打口诀表，纸边带孔，撕下来留毛边", "打印时的噪声与叠好的一沓表"),
    ("286 机箱与绿屏", "80—90 年代", False, "桌上摸得着", "开机要等，风扇声比现在响", "等待自检的那几秒"),
    ("UCDOS", "90 年代", False, "屏幕里的", "装机必装的中文平台", "C:\\> 后敲 UCDOS 再进 WPS"),
    ("汉卡", "80—90 年代", False, "屏幕里的", "插进扩展槽的一块卡；联想汉卡、巨人汉卡、王码 480 都属这类", "打开机箱盖插卡的动作"),
    ("智能 ABC", "1991", False, "屏幕里的", "反面参照：因为五笔强背字根入门难，拼音类输入法才有位置", "当年「学不会五笔就转拼音」的妥协"),
    ("五笔教材 / 手抄口诀本", "80—90 年代", False, "纸上与课堂里", "扉页写名字，边角被翻毛", "上课抄口诀、考前突击背字根"),
    ("四通中英文打字机", "1986—1996", False, "桌上摸得着", "「买四通」曾是买打字机的代名词", "很多人第一次碰「打字」是在打字机上"),
]
m5 = {
    "id": "m5",
    "title": "老物件卡 · 14 件（前 6 张第一版必做）",
    "subtitle": "每张固定五样：物件名 + 年代、一句话是什么、与五笔的关系、一个当年常听见的话 / 身体细节、自绘线描",
    "targetTotal": "每张 55–80 字 × 6 张 ≈ 350–500 字（扩到 14 张 ≈ 800–1100 字）",
    "prompt": prompt_for(
        "老物件卡的统一写法",
        "选物件的唯一标准：学五笔 / 用五笔的人有没有和它发生过身体接触或具体场景。"
        "每张卡固定五样：物件名 + 年代（已给）、一句话说它是什么（不百科）、它和五笔的那层关系（卡片的灵魂）、"
        "一个当年常听见的话或身体细节、自绘线描与出处注脚。",
        "每张 55–80 字，正文 30–50 字一屏读完",
        "不写展馆腔、不堆参数、不用真实产品截图与商标 logo，插画另行自绘；"
        "每件都必须勾回五笔，一旦脱离这层关系就变成数码博物馆了。",
    ),
    "items": [],
}
for name, era, must, group, what, detail in ARTIFACTS:
    m5["items"].append(
        {
            "id": "m5_" + name,
            "title": "%s · %s" % (name, era),
            "min": 45,
            "max": 90,
            "badge": "必做" if must else "扩展",
            "color": "#B65C4A" if must else "#8a8072",
            "hint": "分组：%s｜是什么：%s｜身体细节方向：%s" % (group, what, detail),
            "prompt": prompt_for(
                "老物件卡「%s · %s」" % (name, era),
                "分组：%s。说它是什么：%s。可勾起的身体细节：%s。"
                % (group, what, detail),
                "55–80 字（两到三句）",
                "第一句说它是什么，第二句必须勾回「和五笔的那层关系」，第三句给一句当年常听见的话或手指头的记忆。"
                "参数（容量、CPU 等）要写只放小字注脚，正文不写。",
            ),
        }
    )
modules.append(m5)

# ---------- M6 我的年代 ----------
m6 = {
    "id": "m6",
    "title": "我的年代 · 三问与年代卡",
    "subtitle": "把个人记忆叠到历史时间线上，是 App 最可能的传播点",
    "targetTotal": "约 150–200 字",
    "prompt": prompt_for(
        "「我的年代」模块文案",
        "只问三件事：哪一年学会的、当年第一台机器 / 第一张字根表、谁教你的。"
        "本地保存，一键生成「我的五笔年代卡」可存图分享；分享应是「存下这张卡」，不是拉人。",
        "合计 150–200 字",
        "语气像老朋友问起旧事，不要「填写资料」「完善信息」「立即生成」这类产品腔。",
    ),
    "items": [
        {
            "id": "m6_questions",
            "title": "三个问题的题干与引导语",
            "min": 40,
            "max": 100,
            "hint": "三问：哪一年学会 / 第一台机器或第一张字根表 / 谁教你的；可另加「最后一次用五笔」。",
            "prompt": prompt_for(
                "「我的年代」三个问题的题干与引导语",
                "三问：哪一年学会的、当年第一台机器或第一张字根表、谁教你的；回答均为纯本地保存。",
                "合计 40–100 字",
                "给三句题干 + 一句引导语，换行列出；不要加编号标签。",
            ),
        },
        {
            "id": "m6_card",
            "title": "年代卡上的固定字句",
            "min": 20,
            "max": 60,
            "hint": "1080×1440 海报，含 25 键缩略字根墙 + 用户填的「哪一年学会」+ 一句口诀。",
            "prompt": prompt_for(
                "「我的五笔年代卡」海报上的固定字句",
                "海报含 25 键缩略字根墙、用户填的年份与一句口诀，留白要够。",
                "20–60 字",
                "写一句印在卡片角落的题签语，不写「分享给好友」「扫码」。",
            ),
        },
        {
            "id": "m6_empty",
            "title": "未填写时的空状态提示",
            "min": 10,
            "max": 35,
            "hint": "用户还没填任何内容时显示。",
            "prompt": prompt_for(
                "「我的年代」空状态提示",
                "用户尚未填写任何个人记忆。",
                "10–35 字",
                "一句安静的邀请，不催促、不弹窗。",
            ),
        },
        {
            "id": "m6_export",
            "title": "存图按钮与导出提示",
            "min": 15,
            "max": 45,
            "hint": "用 ImageRenderer 渲染成图存入相册；另外提供个人档案 JSON 导出作本地备份。",
            "prompt": prompt_for(
                "年代卡存图与档案备份的按钮文案",
                "用系统分享面板或存图；另有「导出个人档案 JSON」作纯本地换机备份，不开 iCloud、不开账号。",
                "15–45 字",
                "用「存下这张卡」的措辞，不要「分享到微信」「邀请好友」。",
            ),
        },
    ],
}
modules.append(m6)

# ---------- M7 零碎 UI 与法律页 ----------
m7 = {
    "id": "m7",
    "title": "零碎 UI 与关于页",
    "subtitle": "导航、辨认引导、关于与隐私说明；许可文本已有专门文件，不用重写",
    "targetTotal": "约 200–300 字",
    "prompt": prompt_for(
        "App 零碎界面文案与关于页",
        "四间屋子：字根墙、拆字陈列、年代记、我的年代；随机一字四选一辨认不计分、不计时、不错题本，答完翻出说明牌。",
        "合计 200–300 字",
        "全 App 不出现「开始学习」「测速」「正确率」「闯关」「连胜」「会员」「广告」。",
    ),
    "items": [
        {
            "id": "m7_nav",
            "title": "四间屋子的导航名与一句话副题",
            "min": 30,
            "max": 80,
            "hint": "字根墙 / 拆字陈列 / 年代记 / 我的年代，每间一句 8–15 字副题。",
            "prompt": prompt_for(
                "四间屋子的导航名与一句话副题",
                "四间屋子分别是：字根墙（25 键主展品）、拆字陈列（30–50 个精选字的展品说明牌）、"
                "年代记（史料时间线与老物件卡）、我的年代（个人年表与年代卡）。",
                "合计 30–80 字",
                "每行「屋子名 — 一句副题」，共四行；副题像展签，不像功能说明。",
            ),
        },
        {
            "id": "m7_quiz",
            "title": "四选一辨认的引导语与翻牌措辞",
            "min": 30,
            "max": 80,
            "hint": "随机亮一个字，四个拆法认出对的那个；答完翻出说明牌，不打分不计时。",
            "prompt": prompt_for(
                "「随机一字 · 四选一辨认」的引导语与翻牌措辞",
                "随机亮出单字，四个选项里认出正确的拆字；不记分、不计时、不收错题、不连胜；"
                "答完翻出说明牌，给一句「哦，原来这里该看识别码」的感觉。",
                "合计 30–80 字",
                "给三句：进入时的引导语、选完后的说明牌引导、换一个字时的按钮文案。"
                "严禁出现「答对了」「得分」「正确率」「再来一题挑战」。",
            ),
        },
        {
            "id": "m7_about",
            "title": "关于页自述",
            "min": 30,
            "max": 70,
            "hint": "说明这件 App 是做什么的、给谁看的；不冒用商标或官方名义。",
            "prompt": prompt_for(
                "「关于」页自述",
                "这是一款纯本地、不联网的五笔纪念 App，面向曾经会用五笔的人；编码与拆字数据取自 MIT 开源项目，"
                "史料文字自撰并注明出处。",
                "30–70 字",
                "不写「官方」「王码授权」，不写开发团队宣传语，像一张卡片背面的版权题记。",
            ),
        },
        {
            "id": "m7_privacy",
            "title": "隐私说明",
            "min": 30,
            "max": 70,
            "hint": "无网络、无追踪、无账号、无广告；只有练习进度类本地数据与手动导出。",
            "prompt": prompt_for(
                "隐私说明文案",
                "App 不联网、不追踪、无账号、无广告、无内购；个人年表与纸条仅存本机，"
                "用户可手动导出 JSON 备份或存图。",
                "30–70 字",
                "平实直述，不写法律条文腔；这段会同时用于 App 内关于页与 App Store 隐私说明。",
            ),
        },
        {
            "id": "m7_credits",
            "title": "致谢页引言",
            "min": 20,
            "max": 50,
            "hint": "下方直接附 THIRD_PARTY_NOTICES.txt 与 OFL-1.1.txt 的全文，这里只写一句引子。",
            "prompt": prompt_for(
                "致谢页引言",
                "下方将原样附载三份 MIT 许可与一份 SIL OFL 1.1 字体许可全文（gopherlib/wubi、aardio/wubi-lex、"
                "yanpqi/caiwubi、wubi-lex-etymon-v5.otf）。",
                "20–50 字",
                "只写一句引子，不罗列链接与许可条款（下方已有全文）。",
            ),
        },
    ],
}
modules.append(m7)

DATA = {
    "title": "五笔纪念 App · 文案征集单",
    "subtitle": "主打纪念 / 回忆 · 纯本地 · 只作拆字展示",
    "note": "每条都有可直接复制的写作提示词。你在右侧填好后，点顶部「复制已填内容」整份粘回对话给我即可；内容自动存在本机浏览器里，关掉页面不会丢。",
    "modules": modules,
}

HTML = r"""<!DOCTYPE html>
<html lang="zh-CN">
<head>
<meta charset="UTF-8">
<meta name="viewport" content="width=device-width, initial-scale=1.0">
<title>五笔纪念 App · 文案征集单</title>
<style>
  :root{
    --paper:#F4EFE4; --card:#FBF8F1; --ink:#25211B; --muted:#7A7062;
    --line:#DDD4C4; --line-soft:#EAE2D4; --accent:#B65C4A;
    --green:#1F3A2E; --green-lt:#DCEBE2; --warn:#B98A3C;
    --zone-横:#B65C4A; --zone-竖:#4C7A6B; --zone-撇:#C29A4B; --zone-捺:#6B7FA3; --zone-折:#7E6B96;
  }
  *{box-sizing:border-box}
  html{scroll-behavior:smooth}
  body{margin:0;background:var(--paper);color:var(--ink);
    font-family:-apple-system,BlinkMacSystemFont,"PingFang SC","SF Pro Text","Helvetica Neue",sans-serif;
    font-size:14px;line-height:1.65;-webkit-font-smoothing:antialiased;
    background-image:radial-gradient(rgba(80,65,45,.035) 1px,transparent 1px);background-size:6px 6px}
  a{color:inherit}
  button{font:inherit;cursor:pointer}
  .top{position:sticky;top:0;z-index:20;background:rgba(244,239,228,.96);
    backdrop-filter:blur(8px);border-bottom:1px solid var(--line)}
  .top-in{max-width:1180px;margin:0 auto;padding:14px 22px;display:flex;gap:18px;align-items:center;flex-wrap:wrap}
  .brand{display:flex;align-items:center;gap:12px;margin-right:auto}
  .stamp{width:38px;height:38px;border:1.5px solid var(--accent);color:var(--accent);
    display:grid;place-items:center;font-size:17px;font-weight:600;letter-spacing:.04em;background:var(--card)}
  .brand h1{margin:0;font-size:17px;font-weight:600;letter-spacing:.02em}
  .brand p{margin:1px 0 0;font-size:12px;color:var(--muted);letter-spacing:.03em}
  .actions{display:flex;gap:8px;flex-wrap:wrap;align-items:center}
  .btn{border:1px solid var(--line);background:var(--card);color:var(--ink);
    padding:7px 13px;border-radius:3px;font-size:12.5px;transition:.15s;white-space:nowrap}
  .btn:hover{border-color:var(--muted);background:#fff}
  .btn.primary{background:var(--green);border-color:var(--green);color:#EDF6EF;font-weight:500}
  .btn.primary:hover{background:#2A4B3C}
  .btn.mini{padding:4px 9px;font-size:11.5px}
  .btn.ghost{background:transparent;border-color:transparent;color:var(--muted)}
  .btn.ghost:hover{color:var(--ink);background:rgba(0,0,0,.03)}
  .progress-line{max-width:1180px;margin:0 auto;padding:0 22px 11px;display:flex;gap:16px;align-items:center;flex-wrap:wrap;font-size:12px;color:var(--muted)}
  .bar{flex:1;min-width:140px;max-width:360px;height:4px;background:var(--line);border-radius:2px;overflow:hidden}
  .bar>i{display:block;height:100%;width:0;background:var(--green);transition:width .25s}
  .term{color:var(--green);font-weight:600}
  .layout{max-width:1180px;margin:0 auto;padding:22px;display:grid;grid-template-columns:232px minmax(0,1fr);gap:24px;align-items:start}
  .side{position:sticky;top:118px}
  .side-box{background:var(--card);border:1px solid var(--line);padding:14px 0}
  .side-title{padding:0 14px 10px;font-size:11px;letter-spacing:.12em;color:var(--muted);border-bottom:1px solid var(--line-soft);margin-bottom:4px}
  .nav-item{display:flex;align-items:center;gap:8px;padding:8px 14px;font-size:12.5px;color:var(--ink);text-decoration:none;border-left:2px solid transparent}
  .nav-item:hover{background:rgba(0,0,0,.025)}
  .nav-item.active{border-left-color:var(--accent);background:#F5EDE1}
  .nav-item .num{color:var(--muted);font-variant-numeric:tabular-nums;font-size:11px;min-width:18px}
  .nav-item .cnt{margin-left:auto;font-size:11px;color:var(--muted);font-variant-numeric:tabular-nums}
  .side-note{margin-top:12px;padding:12px 14px;border:1px solid var(--line);background:rgba(251,248,241,.6);font-size:11.5px;color:var(--muted);line-height:1.7}
  .intro{background:var(--card);border:1px solid var(--line);padding:18px 20px;margin-bottom:18px}
  .intro h2{margin:0 0 6px;font-size:15px;font-weight:600}
  .intro p{margin:0;color:var(--muted);font-size:12.5px}
  .mod{margin-bottom:26px;scroll-margin-top:116px}
  .mod-head{display:flex;gap:14px;align-items:flex-start;justify-content:space-between;
    border-bottom:1.5px solid var(--ink);padding-bottom:10px;margin-bottom:14px;flex-wrap:wrap}
  .mod-head h2{margin:0;font-size:17px;font-weight:600;display:flex;align-items:baseline;gap:9px}
  .mod-head h2 em{font-style:normal;font-size:12px;color:var(--accent);font-variant-numeric:tabular-nums;letter-spacing:.06em}
  .mod-head p{margin:4px 0 0;font-size:12px;color:var(--muted)}
  .mod-prompt{background:#F0E9DB;border:1px solid var(--line);border-left:3px solid var(--green);
    padding:12px 14px;margin-bottom:14px}
  .mod-prompt .lb{display:flex;justify-content:space-between;align-items:center;margin-bottom:7px;font-size:11px;letter-spacing:.08em;color:var(--green);font-weight:600}
  .mod-prompt pre{margin:0;white-space:pre-wrap;word-break:break-word;font-family:inherit;font-size:12px;color:#4A443A;line-height:1.7;max-height:none}
  .cards{display:grid;gap:11px}
  .item{background:var(--card);border:1px solid var(--line);padding:13px 15px;transition:border-color .15s}
  .item.filled{border-color:#B8CCBF}
  .item-top{display:flex;gap:10px;align-items:center;flex-wrap:wrap;margin-bottom:8px}
  .badge{font-size:10.5px;font-weight:600;padding:1px 6px;border:1px solid currentColor;color:var(--accent);letter-spacing:.04em}
  .item-top h3{margin:0;font-size:13.5px;font-weight:600}
  .target{margin-left:auto;font-size:11px;color:var(--muted);font-variant-numeric:tabular-nums}
  .hint{font-size:11.5px;color:var(--muted);margin-bottom:9px;line-height:1.6}
  .prompt-box{background:#F6F1E7;border:1px solid var(--line-soft);padding:9px 11px;margin-bottom:9px}
  .prompt-box .phead{display:flex;justify-content:space-between;align-items:center;margin-bottom:5px}
  .prompt-box .phead span{font-size:10.5px;letter-spacing:.08em;color:var(--green);font-weight:600}
  .prompt-box pre{margin:0;white-space:pre-wrap;word-break:break-word;font-family:inherit;font-size:11.5px;color:#514B41;line-height:1.65}
  textarea{width:100%;min-height:62px;resize:vertical;border:1px solid var(--line);background:#FFFDF8;
    color:var(--ink);padding:9px 11px;font:inherit;font-size:13px;line-height:1.7;border-radius:2px;outline:none}
  textarea:focus{border-color:var(--green);box-shadow:0 0 0 2px rgba(31,58,46,.08)}
  .foot{display:flex;justify-content:space-between;align-items:center;margin-top:6px;font-size:11px;color:var(--muted)}
  .foot .ok{color:var(--green);font-weight:600}
  .foot .over{color:var(--warn);font-weight:600}
  .toast{position:fixed;bottom:24px;left:50%;transform:translateX(-50%) translateY(20px);
    background:var(--green);color:#EDF6EF;padding:9px 18px;font-size:12.5px;border-radius:3px;
    opacity:0;pointer-events:none;transition:.22s;z-index:99;box-shadow:0 6px 20px rgba(0,0,0,.15)}
  .toast.show{opacity:1;transform:translateX(-50%) translateY(0)}
  @media(max-width:860px){.layout{grid-template-columns:1fr}.side{position:static}.side-box{display:flex;overflow-x:auto;padding:6px 0}.side-title,.side-note{display:none}.nav-item{white-space:nowrap;border-left:none;border-bottom:2px solid transparent}.nav-item.active{border-bottom-color:var(--accent)}}
</style>
</head>
<body>
<div class="top">
  <div class="top-in">
    <div class="brand">
      <div class="stamp">五</div>
      <div>
        <h1 id="t-title"></h1>
        <p id="t-sub"></p>
      </div>
    </div>
    <div class="actions">
      <button class="btn primary" id="btn-copy-all">复制已填内容给我</button>
      <button class="btn" id="btn-json">下载 JSON</button>
      <button class="btn" id="btn-md">下载 Markdown</button>
      <button class="btn ghost" id="btn-clear">清空</button>
    </div>
  </div>
  <div class="progress-line">
    <span id="stat"></span>
    <div class="bar"><i id="bar"></i></div>
    <span id="stat-words"></span>
  </div>
</div>

<div class="layout">
  <aside class="side">
    <div class="side-box" id="nav"></div>
    <div class="side-note" id="t-note"></div>
  </aside>
  <main>
    <div class="intro">
      <h2>怎么用这一页</h2>
      <p>按模块浏览，每条先点「复制提示词」拿去写，再把正文填进下面的框。填过的内容自动保存在这台电脑的浏览器里；全部填好后点顶部<button class="btn mini" style="margin:0 4px" onclick="document.getElementById('btn-copy-all').click()">复制已填内容给我</button>，整份粘回对话即可。每条提示词也可先整模块复制。</p>
    </div>
    <div id="root"></div>
  </main>
</div>
<div class="toast" id="toast"></div>

<script id="task-data" type="application/json">__DATA__</script>
<script>
const DATA = JSON.parse(document.getElementById('task-data').textContent);
const STORE = 'wubi_copywriter_v1_';
const $ = id => document.getElementById(id);
const esc = s => String(s).replace(/[&<>"']/g, c => ({'&':'&amp;','<':'&lt;','>':'&gt;','"':'&quot;',"'":'&#39;'}[c]));
const items = DATA.modules.flatMap(m => m.items.map(i => ({...i, module: m.title, mid: m.id})));
const len = s => (s || '').replace(/\s/g, '').length;

function save(id, val){ try{ localStorage.setItem(STORE + id, val); }catch(e){} }
function load(id){ try{ return localStorage.getItem(STORE + id) || ''; }catch(e){ return ''; } }

function toast(msg){
  const t = $('toast'); t.textContent = msg; t.classList.add('show');
  clearTimeout(t._h); t._h = setTimeout(()=>t.classList.remove('show'), 1900);
}
async function copyText(text, msg){
  try{
    if(navigator.clipboard && window.isSecureContext){ await navigator.clipboard.writeText(text); }
    else throw new Error('fallback');
  }catch(e){
    const ta = document.createElement('textarea');
    ta.value = text; ta.style.position='fixed'; ta.style.opacity='0';
    document.body.appendChild(ta); ta.select();
    const ok = document.execCommand('copy');
    document.body.removeChild(ta);
    if(!ok){ toast('复制失败，请手动选中文本'); return; }
  }
  toast(msg || '已复制');
}

function render(){
  $('t-title').textContent = DATA.title;
  $('t-sub').textContent = DATA.subtitle;
  $('t-note').textContent = DATA.note;
  $('nav').innerHTML = '<div class="side-title">文案模块</div>' + DATA.modules.map(m =>
    `<a class="nav-item" href="#${m.id}" data-nav="${m.id}"><span class="num">${esc(m.id.slice(1))}</span><span>${esc(m.title.split(' · ')[0])}</span><span class="cnt" id="cnt-${m.id}"></span></a>`
  ).join('');

  $('root').innerHTML = DATA.modules.map(m => `
    <section class="mod" id="${m.id}">
      <div class="mod-head">
        <div>
          <h2><em>${esc(m.id.slice(1).toUpperCase())}</em>${esc(m.title)}</h2>
          <p>${esc(m.subtitle)}</p>
        </div>
        <div class="target">${esc(m.targetTotal)}</div>
      </div>
      <div class="mod-prompt">
        <div class="lb"><span>本模块统一提示词</span>
          <button class="btn mini" data-copy="${esc(m.prompt)}" data-msg="已复制本模块提示词">复制提示词</button></div>
        <pre>${esc(m.prompt)}</pre>
      </div>
      <div class="cards">
        ${m.items.map(it => `
          <div class="item" id="wrap-${it.id}">
            <div class="item-top">
              ${it.badge ? `<span class="badge" style="${it.color ? 'color:'+it.color : ''}">${esc(it.badge)}</span>` : ''}
              <h3>${esc(it.title)}</h3>
              <span class="target">${it.min}–${it.max} 字</span>
            </div>
            ${it.hint ? `<div class="hint">${esc(it.hint)}</div>` : ''}
            <div class="prompt-box">
              <div class="phead"><span>本条提示词</span>
                <button class="btn mini" data-copy="${esc(it.prompt)}" data-msg="已复制提示词">复制提示词</button></div>
              <pre>${esc(it.prompt)}</pre>
            </div>
            <textarea id="in-${it.id}" data-id="${it.id}" placeholder="在这里填写正文…"></textarea>
            <div class="foot"><span class="wc" id="wc-${it.id}">0 / ${it.min}–${it.max} 字</span>
              <span class="state" id="st-${it.id}">待填写</span></div>
          </div>`).join('')}
      </div>
    </section>`).join('');

  document.querySelectorAll('textarea[data-id]').forEach(ta => {
    ta.value = load(ta.dataset.id);
    ta.addEventListener('input', () => { save(ta.dataset.id, ta.value); update(ta.dataset.id); });
    update(ta.dataset.id);
  });
  document.addEventListener('click', e => {
    const b = e.target.closest('[data-copy]');
    if(b) copyText(b.getAttribute('data-copy'), b.getAttribute('data-msg'));
  });
  updateAll();
}

function update(id){
  const ta = $('in-' + id); if(!ta) return;
  const it = items.find(x => x.id === id);
  const n = len(ta.value);
  const wrap = $('wrap-' + id);
  wrap.classList.toggle('filled', n > 0);
  const wc = $('wc-' + id), st = $('st-' + id);
  wc.textContent = n + ' / ' + it.min + '–' + it.max + ' 字';
  wc.className = 'wc'; st.className = 'state';
  if(n === 0){ st.textContent = '待填写'; }
  else if(n < it.min){ st.textContent = '略短'; }
  else if(n > it.max){ wc.classList.add('over'); st.textContent = '略长'; }
  else { wc.classList.add('ok'); st.textContent = '已达标'; }
}

function updateAll(){
  let filled = 0, words = 0;
  DATA.modules.forEach(m => {
    let c = 0;
    m.items.forEach(it => { const v = load(it.id); if(len(v) > 0){ c++; filled++; words += len(v); } });
    $('cnt-' + m.id).textContent = c + '/' + m.items.length;
  });
  $('stat').textContent = '已填 ' + filled + ' / ' + items.length + ' 条';
  $('stat-words').textContent = '累计 ' + words + ' 字';
  $('bar').style.width = (filled / items.length * 100).toFixed(1) + '%';
}

function filledPayload(){
  return DATA.modules.map(m => ({
    module: m.title,
    items: m.items.map(it => ({ title: it.title, prompt参考: it.prompt, 正文: load(it.id) })).filter(x => len(x.正文) > 0)
  })).filter(x => x.items.length > 0);
}
function markdown(){
  const parts = ['# 五笔纪念 App · 文案交付', ''];
  filledPayload().forEach(m => {
    parts.push('## ' + m.module, '');
    m.items.forEach(it => parts.push('### ' + it.title, '', it.正文, ''));
  });
  return parts.join('\n');
}
function download(name, text, mime){
  const blob = new Blob([text], {type: mime});
  const a = document.createElement('a');
  a.href = URL.createObjectURL(blob); a.download = name;
  document.body.appendChild(a); a.click(); document.body.removeChild(a);
  setTimeout(()=>URL.revokeObjectURL(a.href), 1000);
  toast('已下载 ' + name);
}

$('btn-copy-all').onclick = () => {
  const md = markdown();
  if(md.length < 40){ toast('还没有填写任何文案'); return; }
  copyText(md, '已复制全部已填文案，粘回对话给我即可');
};
$('btn-json').onclick = () => {
  const payload = filledPayload();
  if(!payload.length){ toast('还没有填写任何文案'); return; }
  download('wubi_content_filled.json', JSON.stringify(payload, null, 2), 'application/json;charset=utf-8');
};
$('btn-md').onclick = () => {
  if(!filledPayload().length){ toast('还没有填写任何文案'); return; }
  download('wubi_content_filled.md', markdown(), 'text/markdown;charset=utf-8');
};
$('btn-clear').onclick = () => {
  if(!confirm('清空所有已填写的文案？此操作不可撤销。')) return;
  items.forEach(it => { localStorage.removeItem(STORE + it.id); $('in-' + it.id).value = ''; update(it.id); });
  updateAll(); toast('已清空');
};

const obs = new IntersectionObserver(es => {
  es.forEach(e => { if(e.isIntersecting){
    document.querySelectorAll('[data-nav]').forEach(a => a.classList.toggle('active', a.dataset.nav === e.target.id));
  }});
}, {rootMargin: '-120px 0px -65% 0px'});
render();
document.querySelectorAll('.mod').forEach(m => obs.observe(m));
</script>
</body>
</html>
"""

html = HTML.replace("__DATA__", json.dumps(DATA, ensure_ascii=False).replace("</", "<\\/"))
OUT.write_text(html, encoding="utf-8")

total_items = sum(len(m["items"]) for m in modules)
print("written:", OUT, len(html.encode("utf-8")), "bytes")
for m in modules:
    print("  %s %s -> %d items" % (m["id"], m["title"], len(m["items"])))
print("total items:", total_items)
