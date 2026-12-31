import SwiftUI

struct ExhibitView: View {
    let onBack: () -> Void
    let onAbout: () -> Void

    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var useAll = false
    @State private var featuredIndex = 0
    @State private var randomEntry: WubiEntry? = nil
    @State private var contentOpacity: Double = 1
    @State private var revealID = 0
    @State private var selectedKey: KeyInfo? = nil
    @State private var searchOpen = false
    @State private var searchedEntry: WubiEntry? = nil

    private var store: DataStore { DataStore.shared }

    private var current: (char: String, code: String, short: String, steps: [WubiStep],
                          note: String, order: Int, shortLevel: Int?) {
        if let e = searchedEntry {
            let note = store.featuredExhibits.first(where: { $0.entry.char == e.char })?.item.text ?? ""
            return (e.char, e.fullCode.uppercased(), shortText(e), e.steps,
                    note, e.order, e.shortLevel)
        }
        if !useAll, featuredIndex < store.featuredExhibits.count {
            let f = store.featuredExhibits[featuredIndex]
            return (f.entry.char, f.entry.fullCode.uppercased(),
                    shortText(f.entry), f.entry.steps, f.item.text,
                    f.entry.order, f.entry.shortLevel)
        }
        let e = randomEntry ?? store.safeEntries.first!
        return (e.char, e.fullCode.uppercased(), shortText(e), e.steps,
                "", e.order, e.shortLevel)
    }

    var body: some View {
        ZStack {
            AppBackground()
            if let img = bundledImage("assets/decor/el_03_dot_matrix.png") {
                Image(uiImage: img).resizable().scaledToFit().frame(width: 160)
                    .opacity(0.35).offset(x: 120, y: 250).allowsHitTesting(false)
            }

            VStack(spacing: 0) {
                TopBar(title: "拆字陈列", right: "ui_info", rightAction: onAbout,
                       searchAction: {
                           lightTapFeedback()
                           searchOpen = true
                       }, back: onBack)

                // 纸卡：固定高度，内容淡入淡出而按钮位置恒定
                VStack(spacing: 0) {
                    Text(searchedEntry == nil ? "通用规范汉字表 · 一级字" : "查字 · 通用规范汉字表")
                        .font(.system(size: 10, design: .monospaced))
                        .foregroundColor(Color(hex: 0x8A7A62))
                        .tracking(2)
                    Text(current.char)
                        .font(.system(size: 96, weight: .medium))
                        .foregroundColor(Theme.inkOnPaper)
                        .frame(height: 116)
                    Text(codeLine)
                        .font(.system(size: 12, design: .monospaced))
                        .foregroundColor(Color(hex: 0x7A6A52))
                        .tracking(4)
                    if !current.note.isEmpty {
                        Text(current.note)
                            .font(.system(size: 12))
                            .foregroundColor(Theme.inkOnPaper.opacity(0.78))
                            .lineSpacing(5)
                            .multilineTextAlignment(.leading)
                            .padding(.top, 8)
                            .frame(maxWidth: .infinity, alignment: .leading)
                    }

                    paperRule

                    // 拆字次序：逐根落到键位与分区
                    VStack(alignment: .leading, spacing: 4) {
                        sectionTitle("拆字次序")
                        ForEach(Array(current.steps.enumerated()), id: \.offset) { idx, step in
                            let zone = store.zone(for: step.key)
                            HStack(spacing: 8) {
                                Text(ordinal(idx))
                                    .font(.system(size: 11, design: .monospaced))
                                    .foregroundColor(Color(hex: 0x8A7A62))
                                Circle()
                                    .fill(Theme.zoneColor(zone))
                                    .frame(width: 6, height: 6)
                                RootGlyphView(text: step.root, size: 18,
                                              color: Theme.inkOnPaper)
                                    .frame(width: 20, height: 20)
                                Text("→")
                                    .font(.system(size: 11))
                                    .foregroundColor(Color(hex: 0x8A7A62))
                                Text("\(step.key.uppercased()) 键 · \(zone)区")
                                    .font(.system(size: 12, design: .monospaced))
                                    .foregroundColor(Theme.inkOnPaper.opacity(0.86))
                                if step.recognizer == true {
                                    Text("识别码")
                                        .font(.system(size: 10))
                                        .foregroundColor(Color(hex: 0x8A7A62))
                                }
                                Spacer(minLength: 0)
                            }
                        }
                    }
                    .frame(maxWidth: .infinity, alignment: .leading)

                    paperRule

                    // 键位口诀：取首键的 86 版口诀与一级简码
                    if let key = current.steps.first?.key,
                       let info = store.keyInfo(for: key) {
                        VStack(alignment: .leading, spacing: 5) {
                            sectionTitle("键位口诀")
                            Text("\(info.key.uppercased()) · \(info.position) · \(info.mnemonic)")
                                .font(.system(size: 12))
                                .foregroundColor(Theme.inkOnPaper.opacity(0.86))
                            if let levelOne = info.levelOneChar, !levelOne.isEmpty {
                                Text("一级简码 · \(levelOne)")
                                    .font(.system(size: 11, design: .monospaced))
                                    .foregroundColor(Color(hex: 0x8A7A62))
                            }
                        }
                        .frame(maxWidth: .infinity, alignment: .leading)
                    }

                    Spacer(minLength: 0)
                    HStack {
                        Text("第 \(current.order) / 3500 字")
                        Spacer(minLength: 0)
                        if let level = current.shortLevel, level > 0 {
                            Text("\(level)级简码")
                        }
                    }
                    .font(.system(size: 10, design: .monospaced))
                    .foregroundColor(Color(hex: 0x8A7A62))
                }
                .padding(.horizontal, 18)
                .padding(.vertical, 18)
                .frame(height: 480)
                .background(
                    RoundedRectangle(cornerRadius: 8)
                        .fill(Theme.paper)
                        .overlay(RoundedRectangle(cornerRadius: 8)
                            .stroke(Theme.gold.opacity(0.4), lineWidth: 1))
                        .shadow(color: Color(hex: 0x000000).opacity(0.45), radius: 16, x: 0, y: 8)
                )
                .overlay(alignment: .topTrailing) {
                    if let corner = bundledImage("assets/decor/el_02_taped_note.png") {
                        Image(uiImage: corner).resizable().scaledToFit()
                            .frame(width: 112, height: 112)
                            .offset(x: 12, y: -12)
                            .allowsHitTesting(false)
                    }
                }
                .opacity(contentOpacity)

                HStack(spacing: 10) {
                    ForEach(Array(current.steps.enumerated()), id: \.offset) { _, step in
                        KeycapSlot(root: step.root,
                                   key: step.key,
                                   zone: store.zone(for: step.key),
                                   reduceMotion: reduceMotion) {
                            selectedKey = store.keyInfo(for: step.key)
                        }
                    }
                }
                .id(revealID)
                .padding(.top, 18)

                HStack(spacing: 10) {
                    Button { transitionTo { searchedEntry = nil; useAll = !useAll } } label: {
                        Text(useAll ? "全字库 · 3420" : "精选 · 30 字")
                            .font(.system(size: 11))
                            .foregroundColor(Theme.accent)
                            .padding(.horizontal, 12).padding(.vertical, 7)
                            .background(Color(hex: 0x211D18).opacity(0.88))
                            .overlay(RoundedRectangle(cornerRadius: 8).stroke(Theme.line, lineWidth: 1))
                            .clipShape(RoundedRectangle(cornerRadius: 8))
                    }
                    .buttonStyle(SoftPressStyle())
                    Button { searchedEntry = nil; next() } label: {
                        HStack(spacing: 6) {
                            if let img = bundledImage("assets/icons/ui/ui_shuffle.png") {
                                Image(uiImage: img).renderingMode(.template)
                                    .resizable().scaledToFit().frame(width: 16, height: 16)
                                    .foregroundColor(Theme.accent)
                            }
                            Text("换一字").font(.system(size: 11)).foregroundColor(Theme.accent)
                        }
                        .padding(.horizontal, 12).padding(.vertical, 7)
                        .background(Color(hex: 0x211D18).opacity(0.88))
                        .overlay(RoundedRectangle(cornerRadius: 8).stroke(Theme.line, lineWidth: 1))
                        .clipShape(RoundedRectangle(cornerRadius: 8))
                    }
                    .buttonStyle(SoftPressStyle())
                }
                .padding(.top, 14)

                Spacer(minLength: 0)
                Text("只把字拆开看看 · 不计时 · 不评分")
                    .font(.system(size: 11))
                    .foregroundColor(Theme.inkMuted)
                    .padding(.top, 10)
                    .frame(maxWidth: .infinity)
                    .overlay(Rectangle().fill(Theme.line).frame(height: 1), alignment: .top)
            }
            .padding(.horizontal, 22)
            .padding(.top, 44)
            .padding(.bottom, 96)
        }
        .onAppear { if randomEntry == nil { randomEntry = store.safeEntries.randomElement() } }
        .sheet(item: $selectedKey) { info in KeyDetailView(info: info) }
        .sheet(isPresented: $searchOpen) {
            CharSearchView { entry in
                transitionTo { searchedEntry = entry }
            }
        }
    }

    private var paperRule: some View {
        Rectangle()
            .fill(Color(hex: 0xD9C9AE))
            .frame(height: 1)
            .padding(.vertical, 10)
    }

    private func sectionTitle(_ title: String) -> some View {
        Text(title)
            .font(.system(size: 10, design: .monospaced))
            .foregroundColor(Color(hex: 0x8A7A62))
            .tracking(2)
    }

    private func ordinal(_ index: Int) -> String {
        let marks = ["①", "②", "③", "④"]
        return index < marks.count ? marks[index] : "\(index + 1)"
    }

    private var codeLine: String {
        let letters = current.code.map { String($0) }.joined(separator: " ")
        return current.short.isEmpty ? letters : "\(letters) · 简码 \(current.short.uppercased())"
    }

    private func shortText(_ e: WubiEntry) -> String {
        (e.shortCode ?? "").isEmpty ? "" : (e.shortCode ?? "")
    }

    private func next() {
        transitionTo {
            if !useAll {
                if store.featuredExhibits.count > 1 {
                    featuredIndex = (featuredIndex + 1) % store.featuredExhibits.count
                }
            } else {
                randomEntry = store.safeEntries.randomElement()
            }
        }
    }

    /// 纸卡淡出 → 换内容 → 淡入；键帽按次序逐枚轻落，不弹跳不旋转
    private func transitionTo(_ change: @escaping () -> Void) {
        if reduceMotion {
            change()
            revealID += 1
            return
        }
        withAnimation(.easeOut(duration: 0.12)) { contentOpacity = 0.35 }
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.12) {
            change()
            revealID += 1
            withAnimation(.easeOut(duration: 0.22)) { contentOpacity = 1 }
        }
    }
}

/// 单枚键帽：换字时整排同时淡入，不做从左到右的依次闪现，点击可查看该键口诀
private struct KeycapSlot: View {
    let root: String
    let key: String
    let zone: String
    let reduceMotion: Bool
    let action: () -> Void
    @State private var shown = false

    var body: some View {
        Button {
            lightTapFeedback()
            action()
        } label: {
            KeycapView(root: root, key: key, zone: zone)
        }
        .buttonStyle(KeycapPressStyle())
        .opacity(shown ? 1 : 0)
        .onAppear {
            if reduceMotion {
                shown = true
            } else {
                withAnimation(.easeOut(duration: 0.18)) { shown = true }
            }
        }
    }
}

/// 键位详情：86 版口诀、一级简码与本键其他字根，全部来自 keys_86.json
private struct KeyDetailView: View {
    let info: KeyInfo
    @Environment(\.dismiss) private var dismiss

    private var keyRoots: String {
        var s = info.keyName
        if let extra = info.extraRoots, !extra.isEmpty { s += extra }
        return s
    }

    var body: some View {
        ZStack {
            Theme.bg.ignoresSafeArea()
            ScrollView {
                VStack(alignment: .leading, spacing: 14) {
                    HStack {
                        Text("\(info.key.uppercased()) 键")
                            .font(.system(size: 20, weight: .semibold))
                            .foregroundColor(Theme.ink)
                        Spacer()
                        Text("\(info.position) · \(info.zone)区")
                            .font(.system(size: 11, design: .monospaced))
                            .foregroundColor(Theme.gold)
                    }

                    HStack(alignment: .top, spacing: 14) {
                        KeycapView(root: info.keyName, key: info.key, zone: info.zone, width: 84)
                        VStack(alignment: .leading, spacing: 6) {
                            Text(info.mnemonic)
                                .font(.system(size: 15))
                                .foregroundColor(Theme.ink)
                                .lineSpacing(6)
                            if let levelOne = info.levelOneChar, !levelOne.isEmpty {
                                Text("一级简码 · \(levelOne)")
                                    .font(.system(size: 11, design: .monospaced))
                                    .foregroundColor(Theme.gold)
                            }
                        }
                    }

                    Rectangle().fill(Theme.line).frame(height: 1)

                    Text("这一键上的字根")
                        .font(.system(size: 10, design: .monospaced))
                        .foregroundColor(Theme.inkMuted)
                        .tracking(2)
                    LazyVGrid(columns: [GridItem(.adaptive(minimum: 48), spacing: 8)], spacing: 8) {
                        ForEach(Array(keyRoots.enumerated()), id: \.offset) { _, ch in
                            VStack(spacing: 4) {
                                RootGlyphView(text: String(ch), size: 26, color: Theme.ink)
                                    .frame(width: 40, height: 40)
                                Text(info.key.uppercased())
                                    .font(.system(size: 9, design: .monospaced))
                                    .foregroundColor(Theme.inkMuted)
                            }
                            .padding(6)
                            .background(Theme.surface)
                            .overlay(RoundedRectangle(cornerRadius: 8).stroke(Theme.line, lineWidth: 1))
                            .clipShape(RoundedRectangle(cornerRadius: 8))
                        }
                    }

                    Text("五笔字型 86 版 · 纯本地只读")
                        .font(.system(size: 10))
                        .foregroundColor(Theme.inkMuted)
                        .padding(.top, 6)
                }
                .padding(22)
            }
        }
        .presentationDetents([.medium, .large])
        .presentationDragIndicator(.visible)
        .presentationCornerRadius(16)
    }
}

/// 查一个字：输入汉字即显示字根与键位，只用本地 3500 字库
private struct CharSearchView: View {
    let onSelect: (WubiEntry) -> Void
    @Environment(\.dismiss) private var dismiss
    @State private var query = ""
    @State private var previewEntry: WubiEntry? = nil

    private var store: DataStore { DataStore.shared }

    private var trimmed: String {
        query.trimmingCharacters(in: .whitespacesAndNewlines)
    }

    private var firstChar: String? { trimmed.first.map(String.init) }

    private var isCJK: Bool {
        guard let value = firstChar?.unicodeScalars.first?.value else { return false }
        return (0x4E00...0x9FFF).contains(value)
    }

    private var found: WubiEntry? {
        guard isCJK, let ch = firstChar, let entry = store.entry(ch) else { return nil }
        guard !(entry.needsReview ?? false), !entry.steps.isEmpty else { return nil }
        return entry
    }

    var body: some View {
        ZStack {
            Theme.bg.ignoresSafeArea()
            VStack(spacing: 0) {
                HStack(spacing: 10) {
                    Button { dismiss() } label: { IconBox(name: "ui_back") }
                        .buttonStyle(SoftPressStyle(scale: 0.94, opacity: 0.8))
                        .accessibilityLabel("返回")
                    Text("查一个字").font(.system(size: 14)).tracking(2).foregroundColor(Theme.ink)
                    Spacer()
                    Text("3500 字库")
                        .font(.system(size: 10, design: .monospaced))
                        .foregroundColor(Theme.inkMuted)
                }
                .padding(.bottom, 12)

                TextField("输入一个汉字", text: $query)
                    .textFieldStyle(.plain)
                    .font(.system(size: 20))
                    .foregroundColor(Theme.ink)
                    .autocorrectionDisabled()
                    .textInputAutocapitalization(.never)
                    .padding(.horizontal, 14)
                    .padding(.vertical, 12)
                    .background(Theme.surface)
                    .overlay(RoundedRectangle(cornerRadius: 10).stroke(Theme.line, lineWidth: 1))
                    .clipShape(RoundedRectangle(cornerRadius: 10))

                if trimmed.count > 1 {
                    Text("按第一个字查询")
                        .font(.system(size: 10))
                        .foregroundColor(Theme.inkMuted)
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .padding(.top, 6)
                }

                ScrollView(showsIndicators: false) {
                    VStack(spacing: 12) {
                        if trimmed.isEmpty, let preview = previewEntry {
                            HStack(spacing: 8) {
                                Text("随机一字 · 输入可查")
                                    .font(.system(size: 10, design: .monospaced))
                                    .foregroundColor(Theme.inkMuted)
                                    .tracking(1)
                                Spacer(minLength: 0)
                                Button {
                                    lightTapFeedback()
                                    previewEntry = store.safeEntries.randomElement()
                                } label: {
                                    HStack(spacing: 4) {
                                        Image(systemName: "shuffle")
                                            .font(.system(size: 11))
                                        Text("换一字")
                                            .font(.system(size: 11))
                                    }
                                    .foregroundColor(Theme.accent)
                                }
                                .buttonStyle(SoftPressStyle())
                            }
                            resultCard(preview)
                            openInExhibit(preview)
                        } else if let entry = found {
                            resultCard(entry)
                            openInExhibit(entry)
                        } else if firstChar != nil && !isCJK {
                            hint("请输入一个汉字")
                        } else if let ch = firstChar, store.entry(ch) != nil {
                            hint("「\(ch)」暂未核校，先不展示拆字")
                        } else if let ch = firstChar {
                            hint("字库里没有「\(ch)」")
                        } else {
                            hint("输入一个汉字，看看它由哪些字根组成")
                            Text("通用规范汉字表 3500 字 · 仅展示已核校拆字 · 纯本地查询")
                                .font(.system(size: 10))
                                .foregroundColor(Theme.inkMuted)
                                .multilineTextAlignment(.center)
                        }
                    }
                    .padding(.top, 16)
                }
            }
            .padding(.horizontal, 22)
            .padding(.top, 44)
            .padding(.bottom, 28)
        }
        .onAppear {
            if previewEntry == nil { previewEntry = store.safeEntries.randomElement() }
        }
        .presentationDetents([.medium, .large])
        .presentationDragIndicator(.visible)
        .presentationCornerRadius(16)
    }

    private func openInExhibit(_ entry: WubiEntry) -> some View {
        Button {
            lightTapFeedback()
            onSelect(entry)
            dismiss()
        } label: {
            Text("在拆字页看这个字")
                .font(.system(size: 12))
                .foregroundColor(Theme.accent)
                .padding(.horizontal, 14)
                .padding(.vertical, 8)
                .overlay(RoundedRectangle(cornerRadius: 8).stroke(Theme.line, lineWidth: 1))
        }
        .buttonStyle(SoftPressStyle())
    }

    private func resultCard(_ entry: WubiEntry) -> some View {
        VStack(alignment: .leading, spacing: 0) {
            HStack(alignment: .top) {
                VStack(alignment: .leading, spacing: 2) {
                    Text("第 \(entry.order) / 3500 字")
                        .font(.system(size: 10, design: .monospaced))
                        .foregroundColor(Color(hex: 0x8A7A62))
                        .tracking(2)
                    Text(entry.char)
                        .font(.system(size: 64, weight: .medium))
                        .foregroundColor(Theme.inkOnPaper)
                        .frame(height: 78)
                }
                Spacer(minLength: 0)
                VStack(alignment: .trailing, spacing: 4) {
                    Text(entry.fullCode.uppercased())
                        .font(.system(size: 14, design: .monospaced))
                        .foregroundColor(Color(hex: 0x7A6A52))
                        .tracking(3)
                    if let level = entry.shortLevel, level > 0 {
                        Text("\(level)级简码")
                            .font(.system(size: 10, design: .monospaced))
                            .foregroundColor(Color(hex: 0x8A7A62))
                    }
                }
                .padding(.top, 16)
            }

            paperRule

            Text("字根")
                .font(.system(size: 10, design: .monospaced))
                .foregroundColor(Color(hex: 0x8A7A62))
                .tracking(2)
            HStack(spacing: 8) {
                ForEach(Array(entry.steps.enumerated()), id: \.offset) { _, step in
                    let zone = store.zone(for: step.key)
                    VStack(spacing: 4) {
                        RootGlyphView(text: step.root, size: 26, color: Theme.inkOnPaper)
                            .frame(width: 42, height: 42)
                            .background(
                                RoundedRectangle(cornerRadius: 8)
                                    .fill(Theme.zoneColor(zone).opacity(0.35))
                            )
                        Text(step.key.uppercased())
                            .font(.system(size: 10, design: .monospaced))
                            .foregroundColor(Color(hex: 0x7A6A52))
                    }
                }
            }
            .frame(maxWidth: .infinity, alignment: .leading)

            paperRule

            VStack(alignment: .leading, spacing: 4) {
                ForEach(Array(entry.steps.enumerated()), id: \.offset) { idx, step in
                    let zone = store.zone(for: step.key)
                    HStack(spacing: 8) {
                        Text(ordinal(idx))
                            .font(.system(size: 11, design: .monospaced))
                            .foregroundColor(Color(hex: 0x8A7A62))
                        Circle().fill(Theme.zoneColor(zone)).frame(width: 6, height: 6)
                        RootGlyphView(text: step.root, size: 18, color: Theme.inkOnPaper)
                            .frame(width: 20, height: 20)
                        Text("→")
                            .font(.system(size: 11))
                            .foregroundColor(Color(hex: 0x8A7A62))
                        Text("\(step.key.uppercased()) 键 · \(zone)区")
                            .font(.system(size: 12, design: .monospaced))
                            .foregroundColor(Theme.inkOnPaper.opacity(0.86))
                        if step.recognizer == true {
                            Text("识别码")
                                .font(.system(size: 10))
                                .foregroundColor(Color(hex: 0x8A7A62))
                        }
                        Spacer(minLength: 0)
                    }
                }
            }
        }
        .padding(.horizontal, 18)
        .padding(.vertical, 18)
        .background(
            RoundedRectangle(cornerRadius: 8)
                .fill(Theme.paper)
                .overlay(RoundedRectangle(cornerRadius: 8)
                    .stroke(Theme.gold.opacity(0.4), lineWidth: 1))
        )
    }

    private var paperRule: some View {
        Rectangle()
            .fill(Color(hex: 0xD9C9AE))
            .frame(height: 1)
            .padding(.vertical, 10)
    }

    private func ordinal(_ index: Int) -> String {
        let marks = ["①", "②", "③", "④"]
        return index < marks.count ? marks[index] : "\(index + 1)"
    }

    private func hint(_ text: String) -> some View {
        Text(text)
            .font(.system(size: 12))
            .foregroundColor(Theme.inkMuted)
            .multilineTextAlignment(.center)
            .frame(maxWidth: .infinity)
            .padding(.vertical, 40)
    }
}
