import Foundation

// MARK: - content.json
struct ContentFile: Decodable {
    let meta: ContentMeta?
    let modules: [ContentModule]
}

struct ContentMeta: Decodable {
    let title: String?
    let scheme: String?
    let status: String?
}

struct ContentModule: Decodable {
    let id: String
    let title: String?
    let items: [ContentItem]
}

struct ContentItem: Decodable {
    let id: String
    let title: String
    let text: String
}

// MARK: - data/wubi86_3500.json
struct WubiFile: Decodable {
    let entries: [WubiEntry]
}

struct WubiEntry: Decodable {
    let order: Int
    let char: String
    let codes: [String]
    let fullCode: String
    let shortCode: String?
    let shortLevel: Int?
    let roots: String
    let steps: [WubiStep]
    let needsReview: Bool?
}

struct WubiStep: Decodable {
    let root: String
    let key: String
    let recognizer: Bool?
}

// MARK: - data/keys_86.json
struct KeysFile: Decodable {
    let scheme: String?
    let keys: [KeyInfo]
}

struct KeyInfo: Decodable, Identifiable {
    var id: String { key }
    let key: String
    let position: String
    let zone: String
    let keyName: String
    let mnemonic: String
    let extraRoots: String?
    let levelOneChar: String?
}

// MARK: - data/quiz_cards.json
struct QuizFile: Decodable {
    let meta: QuizMeta?
    let cards: [QuizCard]
}

struct QuizMeta: Decodable {
    let mode: String?
    let cardCount: Int?
}

struct QuizCard: Decodable, Identifiable {
    let id: String
    let order: Int
    let char: String
    let fullCode: String
    let options: [QuizOption]
    let explain: String?
}

struct QuizOption: Decodable {
    let label: String
    let steps: [QuizStep]
    let correct: Bool
}

struct QuizStep: Decodable {
    let text: String
    let key: String
    let recognizer: Bool?
}

// MARK: - data/root_glyphs.json
struct RootGlyphsFile: Decodable {
    let canvas: Int?
    let glyphs: [String: RootGlyph]
}

struct RootGlyph: Decodable {
    let label: String?
    let image: String
    let affectedChars: Int?
}
