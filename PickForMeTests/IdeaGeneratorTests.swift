import XCTest
@testable import PickForMe

final class IdeaGeneratorTests: XCTestCase {
    func testHasHundredsOfCombinationsPerCategory() {
        let generator = IdeaGenerator()
        XCTAssertGreaterThan(generator.combinationCount(for: .atHome), 200)
        XCTAssertGreaterThan(generator.combinationCount(for: .goOut), 200)
    }

    func testIdeasMatchCategoryAndAreUnique() {
        var rng = SeededRandomNumberGenerator(seed: 11)
        let ideas = IdeaGenerator().ideas(count: 50, category: .goOut, using: &rng)
        XCTAssertEqual(ideas.count, 50)
        XCTAssertTrue(ideas.allSatisfy { $0.category == .goOut && $0.isGenerated })
        XCTAssertEqual(Set(ideas.map(\.dedupeKey)).count, ideas.count)
    }

    func testNoPlaceholderLeftBehind() {
        let generator = IdeaGenerator()
        for template in generator.templates {
            for option in template.options {
                let idea = template.makeIdea(option: option, twist: nil)
                XCTAssertFalse(idea.title.contains("{x}"), idea.title)
                XCTAssertFalse(idea.details.contains("{x}"), idea.details)
                XCTAssertFalse(idea.instructions.joined().contains("{x}"), idea.title)
                XCTAssertFalse(idea.emoji.isEmpty)
            }
        }
    }

    func testRespectsExclusions() {
        var rng = SeededRandomNumberGenerator(seed: 12)
        let generator = IdeaGenerator()
        let first = generator.ideas(count: 30, category: .atHome, using: &rng)
        let second = generator.ideas(count: 30, category: .atHome, excluding: Set(first.map(\.dedupeKey)), using: &rng)
        XCTAssertTrue(Set(first.map(\.dedupeKey)).isDisjoint(with: second.map(\.dedupeKey)))
    }

    func testSameTitleGivesSameStableID() {
        let template = IdeaGenerator().templates[0]
        let a = template.makeIdea(option: template.options[0], twist: nil)
        let b = template.makeIdea(option: template.options[0], twist: "Invite someone to join you.")
        XCTAssertEqual(a.id, b.id)
    }

    func testComposerMixesIdeasIntoTheWheel() {
        var rng = SeededRandomNumberGenerator(seed: 13)
        let library = (0..<30).map { ActivityItem(title: "Home \($0)", emoji: "🏠", details: "", category: .atHome, duration: 10, source: .library(UUID())) }
        let composer = DeckComposer(ideas: IdeaGenerator())
        let deck = composer.compose(mode: .atHome, library: library, using: &rng)
        XCTAssertEqual(deck.count, 8)
        XCTAssertEqual(deck.filter(\.isGenerated).count, 2)
        XCTAssertEqual(Set(deck.map(\.dedupeKey)).count, 8)
    }

    func testIdeasFillAnEmptyLibrary() {
        var rng = SeededRandomNumberGenerator(seed: 14)
        let composer = DeckComposer(ideas: IdeaGenerator())
        let deck = composer.compose(mode: .surprise, library: [], using: &rng)
        XCTAssertEqual(deck.count, 8)
        XCTAssertEqual(deck.filter { $0.category == .atHome }.count, 4)
        XCTAssertEqual(deck.filter { $0.category == .goOut }.count, 4)
    }

    func testWithoutIdeasNothingIsGenerated() {
        var rng = SeededRandomNumberGenerator(seed: 15)
        let library = (0..<30).map { ActivityItem(title: "Out \($0)", emoji: "🌎", details: "", category: .goOut, duration: 10, source: .library(UUID())) }
        let deck = DeckComposer().compose(mode: .goOut, library: library, using: &rng)
        XCTAssertFalse(deck.contains(where: \.isGenerated))
    }
}
