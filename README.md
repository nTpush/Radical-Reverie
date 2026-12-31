# 字根旧梦 · 基础说明

> 纯本地单机 App：不联网、无账号、无云端同步、无广告与内购。所有数据仅保存在用户设备本机。
> 本文件随 App 目录自动创建，可在工作台「内容数据」里直接修改。

## 1. 基本信息（上架前逐项核对）

| 项目 | 内容 |
|---|---|
| 中文显示名 | 字根旧梦 |
| 文件夹名 / 工程名 | 忆五笔 |
| Bundle ID | `com.chunjian.zigenjiumeng`（工程已填，上架前核对） |
| 版本号 / 构建号 | 待填 / 待填 |
| 最低系统 / Swift | 待填 / 待填 |
| 开发团队 / 签名 | 待填 / 待填 |
| 定价 / 上架地区 | 待填 |
| 开发者 / 审核联系邮箱 | 1095950397@qq.com |
| 隐私政策联系邮箱 | 1095950397@qq.com |

工程建好后，工作台「基本信息」会自动读取 Xcode 元信息（届时 `CFBundleDisplayName` / `INFOPLIST_KEY_CFBundleDisplayName` 应填「字根旧梦」），并可一键复制路径；尚未建工程时以本表「中文显示名」为准。文件夹名保留「忆五笔」不变，避免打断现有素材与路径。邮箱如更换，直接改本表即可。

## 2. 离线与隐私要点

- 不发起任何网络请求，不收集、不上传任何用户数据。
- 无登录注册、无第三方统计 SDK、无广告追踪。
- 数据仅存本机（UserDefaults / 本地数据库 / App 沙盒文件）。
- 上架隐私标签可填「不收集数据」；若平台要求隐私政策链接，可放 `docs/privacy.html`，写明联系邮箱 `1095950397@qq.com`，并说明「本应用完全离线运行，不收集任何数据」。

## 3. 上架材料清单

- [ ] 1024×1024 App 图标（无透明通道）
- [ ] 各尺寸设备截图（按目标机型）
- [ ] 中文显示名、副标题、关键词、应用描述
- [ ] 确认 App Store 审核联系邮箱与隐私政策联系邮箱（1095950397@qq.com）
- [ ] 隐私政策说明（如平台要求）
- [ ] 第三方素材 / 字体许可（保留原许可文本）
- [ ] 审核备注中说明「纯离线单机，无需联网权限」

## 4. 目录约定

- `assets/images|video|audio|fonts|text/`：App 实际使用的素材，工作台「素材 → App 使用中」默认显示。
- `content.json`：App 运行时读取的文案 / 内容数据真源（按 `modules[].items[]` 组织）。
- `data/`：字库、题库、配置表等内容数据与生成脚本。
- `docs/`：上架文档、隐私政策页、说明文件。
- 工作台按磁盘实时扫描，在访达里直接增删文件也会同步显示；替换「使用中」文件即覆盖真实资源。

## 5. 缺失字根的图片补缺

- `assets/root_glyphs/` 存放 3 个 OTF 未收录字根的透明 PNG（黑字透明底、128×128 统一画布）：`E816`（𠂇 / 大字头）、`E826`（龵 / 手字头）、`E82B`（牜 / 牛字旁）。
- `data/root_glyphs.json` 为码位 → 图片映射表。展示层解析 `data/wubi86_3500.json` 的 `roots` 与 `steps[].root` 时，命中码位即渲染对应图片，其余字根继续由 `assets/fonts/wubi-lex-etymon-v5.otf` 显示；原 `roots` 字符串保留不改。
- `data/缺失字根核对.html` 为 69 个受影响汉字的渲染核对页，可在工作台「HTML 页面」中打开。

## 6. 视觉基调与背景图

- `assets/images/app_background.jpg`（1290×2796，适配 iPhone 9:19.5 3x 屏）：由用户提供的氛围参考图重绘清理而来，已去除状态栏、假导航、卡片文字与水印，保留深色桌面、复古键盘、泛黄纸边与暗金细线；上中部留有大面积暗区用于叠放真实卡片。
- 色板与背景绑定见 `design.json`（`theme.palette` / `theme.backgroundImage`）；原参考图留档在 `data/review/ui_reference.jpg`，不参与 App 素材展示。
- 背景图上的键盘仅为氛围元素，不含五笔字根标注；App 内的字根与键位展示一律以校订后的 `data/keys_86.json`、`data/wubi86_3500.json` 和 `data/root_glyphs.json` 为准。

## 7. 必备图片清单与网页上交

- `data/必备图片清单.html`：列出 10 项必备图片（1024 图标、3 张 App Store 截图、老物件卡前 6 张）与 8 项可选老物件卡，每项附可复制的生图提示词、规格与目标落盘路径。
- 在工作台「HTML 页面」中打开：选择本地图片后可勾选「自动去水印 + 裁切」（默认开启，图标项默认关闭），网页自动去除右下角 AI 水印并按该条目规格裁切 / 暗底留白适配，预览确认后点「确认提交到 App」才写入对应 `assets/...` 路径；未提交不落盘。以 `file://` 单独打开时只可复制提示词与预览，提交需在工作台中运行。

## 8. 视觉规范与界面预览

- `data/视觉规范.html`：以 `design.json` 为准的视觉规范页，覆盖色板与字根分区色、字体层级、390×844 版式尺寸、键帽 / 纸卡 / 入口行 / 选项卡 / 反馈条 / 底部 3 Tab 栏组件、6 枚线性 UI 图标与 18 枚透明装饰元素的已用 / 备用清单、使用准则与资源索引。
- `data/ui_preview.html`：4 屏静态界面视觉稿（封面首页 / 拆字陈列 / 四选一辨认 / 老物件陈列），使用真实 `wubi86_3500.json`、`quiz_cards.json` 数据与上列素材，仅作预览，不改动 App 运行时文件。老物件陈列列出全部 14 条（`content.json m5`），01—06 已配图自动显示，07—14 显示「待配图」与目标路径占位；把图片按 `data/必备图片清单.html` 的路径放进 `assets/objects/` 并刷新本页即自动显示，右上角同步显示「已配图 X / 14」。
- 两页均通过 `/api/file` 读取 App 目录内图片与字体，在工作台「HTML 页面」中打开即可完整显示；直接以 `file://` 打开使用相对路径。

## 9. 代码工程（SwiftUI，纯本地）

- 工程文件 `ZiGenJiuMeng.xcodeproj`（iOS 17.0+，SwiftUI，无第三方依赖、无网络权限）；`Info.plist` 中 `CFBundleDisplayName` = 字根旧梦，`UIAppFonts` 注册随附 OTF 字根字体。
- `Sources/`：数据层 `Models.swift` / `DataStore.swift` 只读解码 `content.json`、`data/wubi86_3500.json`、`keys_86.json`、`quiz_cards.json`、`root_glyphs.json`；`Theme.swift` 对齐 `design.json`；`Views/` 为封面、拆字陈列、四选一辨认、老物件陈列、关于/隐私与底部 3 Tab。
- `Resources/copy_assets.sh` 在每次构建时从真实素材目录同步运行时资源（含 14 张老物件、18 张装饰、6 枚 UI 图标、3 张补缺字根 PNG、字体与后台图），保证磁盘即唯一真源；同时同步 1024 图标到 `Assets.xcassets/AppIcon.appiconset/`。
- 拆字页第一版默认取 `m3` 精选 30 字（文案齐全且无待核），可切换全字库 3420 条安全条目（自动排除 78 条 `needsReview` 与 80 条空 steps）；辨认页直接使用 1200 张无待核题卡。
- 拆字页右上角放大镜可查字：空输入时随机展示一字及其字根（可「换一字」），输入汉字即按输入列出字根、键位与分区，可跳转至拆字页细看；仅取 3500 字库已核校条目，不联网、不计分。键帽格与封面入口卡带实体下沉按压感与轻触震动。
- 命令行模拟器构建（沙箱环境需禁用 swiftc 插件沙箱）：`xcodebuild -project ZiGenJiuMeng.xcodeproj -scheme ZiGenJiuMeng -configuration Debug -sdk iphonesimulator -destination 'generic/platform=iOS Simulator' CODE_SIGNING_ALLOWED=NO OTHER_SWIFT_FLAGS=-disable-sandbox build`。真机与上架需在 Xcode 中配置自己的 Apple Developer 签名团队。
