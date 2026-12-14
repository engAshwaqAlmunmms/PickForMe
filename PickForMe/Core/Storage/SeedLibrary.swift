import Foundation

/// Translated text for a default activity.
struct SeedTranslation: Decodable, Hashable {
    let title: String
    let description: String
    let instructions: [String]
    let requiredItems: [String]
}

/// One default activity as stored in `Activities.json`.
struct SeedActivity: Decodable, Hashable {
    let seedKey: String
    let title: String
    let emoji: String
    let category: ActivityCategory
    let duration: Int
    let difficulty: Difficulty
    let description: String
    let instructions: [String]
    let requiredItems: [String]
    /// Arabic text. English is the base text above.
    let ar: SeedTranslation?

    func translation(for language: String) -> SeedTranslation? {
        language == AppLanguage.arabic ? ar : nil
    }
}

enum SeedLibraryError: Error {
    case missingResource(String)
}

/// Loads the bundled default activities.
enum SeedLibrary {
    static let resourceName = "Activities"

    static func load(from bundle: Bundle = .main) throws -> [SeedActivity] {
        guard let url = bundle.url(forResource: resourceName, withExtension: "json") else {
            throw SeedLibraryError.missingResource("\(resourceName).json")
        }
        return try decode(Data(contentsOf: url))
    }

    static func decode(_ data: Data) throws -> [SeedActivity] {
        try JSONDecoder().decode([SeedActivity].self, from: data)
    }

    /// Bundled seeds by `seedKey`, loaded once.
    static let byKey: [String: SeedActivity] = {
        let seeds = (try? load()) ?? []
        return Dictionary(seeds.map { ($0.seedKey, $0) }, uniquingKeysWith: { first, _ in first })
    }()

    /// The translated text of a default activity, or nil for English or unknown keys.
    static func translation(for seedKey: String, language: String) -> SeedTranslation? {
        guard language != AppLanguage.english else { return nil }
        return byKey[seedKey]?.translation(for: language)
    }
}
