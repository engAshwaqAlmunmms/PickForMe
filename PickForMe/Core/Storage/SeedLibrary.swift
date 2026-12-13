import Foundation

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
}
