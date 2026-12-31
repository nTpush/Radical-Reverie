import Foundation
import SwiftUI

/// 纯本地只读数据仓库：所有内容来自 App Bundle 内的真实数据文件。
/// 磁盘即唯一真源；不联网、不写用户数据、不做账号与同步。
final class DataStore {
    static let shared = DataStore()

    let content: ContentFile
    let wubi: WubiFile
    let keys: KeysFile
    let quiz: QuizFile
    let rootGlyphs: RootGlyphsFile

    /// 码位（Unicode.Scalar.Value）→ bundle 内透明 PNG 路径
    let glyphImages: [UInt32: String]

    /// 文案 id → 文案条目
    private let contentById: [String: ContentItem]
    /// 汉字 → 字库条目
    private let entryByChar: [String: WubiEntry]

    /// 第一版拆字陈列可用的字：m3 精选 30 字（文案齐全、无待核、无空 steps）
    let featuredExhibits: [(item: ContentItem, entry: WubiEntry)]

    /// 全字库中可安全展示拆字的条目（排除 needsReview 与空 steps）
    let safeEntries: [WubiEntry]

    /// 老物件 14 条（文案 + bundle 图片路径）
    let objects: [ObjectItem]

    let rootFontName = "wubiLexEtymon"

    private init() {
        content = DataStore.load("content.json")
        wubi = DataStore.load("data/wubi86_3500.json")
        keys = DataStore.load("data/keys_86.json")
        quiz = DataStore.load("data/quiz_cards.json")
        rootGlyphs = DataStore.load("data/root_glyphs.json")

        var texts: [String: ContentItem] = [:]
        for module in content.modules {
            for item in module.items { texts[item.id] = item }
        }
        contentById = texts

        var byChar: [String: WubiEntry] = [:]
        for entry in wubi.entries { byChar[entry.char] = entry }
        entryByChar = byChar

        var glyphMap: [UInt32: String] = [:]
        for (code, glyph) in rootGlyphs.glyphs {
            let hex = code.replacingOccurrences(of: "U+", with: "")
            if let value = UInt32(hex, radix: 16) { glyphMap[value] = glyph.image }
        }
        glyphImages = glyphMap

        safeEntries = wubi.entries.filter { !($0.needsReview ?? false) && !$0.steps.isEmpty }

        var featured: [(ContentItem, WubiEntry)] = []
        for item in content.modules.first(where: { $0.id == "m3" })?.items ?? [] {
            let ch = item.title.replacingOccurrences(of: "「", with: "")
                .replacingOccurrences(of: "」", with: "")
            if let entry = byChar[ch], !(entry.needsReview ?? false), !entry.steps.isEmpty {
                featured.append((item, entry))
            }
        }
        featuredExhibits = featured

        var objItems: [ObjectItem] = []
        if let m5 = content.modules.first(where: { $0.id == "m5" }) {
            for (idx, item) in m5.items.enumerated() {
                let stem = item.id.replacingOccurrences(of: "m5_", with: "")
                    .replacingOccurrences(of: " / ", with: "_")
                    .replacingOccurrences(of: " ", with: "_")
                let path = String(format: "assets/objects/%02d_m5_%@.png", idx + 1, stem)
                let parts = item.title.split(separator: " · ", maxSplits: 1)
                objItems.append(ObjectItem(
                    no: String(format: "%02d", idx + 1),
                    name: parts.first.map(String.init) ?? item.title,
                    year: parts.count > 1 ? String(parts[1]) : "",
                    text: item.text,
                    imagePath: path
                ))
            }
        }
        objects = objItems
    }

    private static func load<T: Decodable>(_ relativePath: String) -> T {
        guard let url = Bundle.main.url(forResource: relativePath, withExtension: nil),
              let data = try? Data(contentsOf: url),
              let decoded = try? JSONDecoder().decode(T.self, from: data) else {
            fatalError("本地资源读取失败：\(relativePath)")
        }
        return decoded
    }

    func text(_ id: String) -> String { contentById[id]?.text ?? "" }
    func title(_ id: String) -> String { contentById[id]?.title ?? "" }
    func entry(_ char: String) -> WubiEntry? { entryByChar[char] }

    /// 键位信息（口诀 / 键位号 / 分区 / 一级简码）
    func keyInfo(for key: String) -> KeyInfo? {
        keys.keys.first(where: { $0.key.lowercased() == key.lowercased() })
    }

    /// 键位分区（横 / 竖 / 撇 / 捺 / 折）
    func zone(for key: String) -> String {
        keyInfo(for: key)?.zone ?? "横"
    }
}

struct ObjectItem: Identifiable {
    var id: String { no }
    let no: String
    let name: String
    let year: String
    let text: String
    let imagePath: String
}
