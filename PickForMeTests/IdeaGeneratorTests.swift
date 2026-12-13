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
        let ideas = IdeaGenerator(language: AppLanguage.english).ideas(count: 50, category: .goOut, using: &rng)
        XCTAssertEqual(ideas.count, 50)
        XCTAssertTrue(ideas.allSatisfy { $0.category == .goOut && $0.isGenerated })
        XCTAssertEqual(Set(ideas.map(\.dedupeKey)).count, ideas.count)
    }

    func testNoPlaceholderLeftBehind() {
        let generator = IdeaGenerator()
        for template in generator.templates {
            for index in template.options.indices {
                for language in [AppLanguage.english, AppLanguage.arabic] {
                    let idea = template.makeIdea(optionIndex: index, language: language)
                    XCTAssertFalse(idea.title.contains("{x}"), idea.title)
                    XCTAssertFalse(idea.details.contains("{x}"), idea.details)
                    XCTAssertFalse(idea.instructions.joined().contains("{x}"), idea.title)
                    XCTAssertFalse(idea.emoji.isEmpty)
                }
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
        let a = template.makeIdea(optionIndex: 0)
        let b = template.makeIdea(optionIndex: 0, twistIndex: 0)
        let arabic = template.makeIdea(optionIndex: 0, language: AppLanguage.arabic)
        XCTAssertEqual(a.id, b.id)
        XCTAssertEqual(a.id, arabic.id, "The same idea keeps its identity in every language")
        XCTAssertNotEqual(a.title, arabic.title)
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

    func testEveryTemplateHasAMatchingArabicTranslation() {
        for template in IdeaLibrary.templates {
            let arabic = IdeaLibrary.arabic[template.title]
            XCTAssertNotNil(arabic, "Missing Arabic for \(template.title)")
            XCTAssertEqual(arabic?.options.count, template.options.count, template.title)
        }
        XCTAssertEqual(IdeaLibrary.arabicTwists.count, IdeaLibrary.twists.count)
    }

    func testArabicIdeasAreWrittenInArabic() {
        var rng = SeededRandomNumberGenerator(seed: 16)
        let ideas = IdeaGenerator(language: AppLanguage.arabic).ideas(count: 20, category: .atHome, using: &rng)
        XCTAssertEqual(ideas.count, 20)
        for idea in ideas {
            XCTAssertTrue(idea.title.unicodeScalars.contains { (0x0600...0x06FF).contains($0.value) }, idea.title)
        }
    }
}
