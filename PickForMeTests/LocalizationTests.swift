import XCTest
@testable import PickForMe

final class LocalizationTests: XCTestCase {
    func testEveryDefaultActivityHasArabic() throws {
        for seed in try SeedLibrary.load() {
            let arabic = try XCTUnwrap(seed.ar, "Missing Arabic for \(seed.title)")
            XCTAssertFalse(arabic.title.isEmpty)
            XCTAssertFalse(arabic.instructions.isEmpty, seed.title)
            XCTAssertTrue(arabic.title.unicodeScalars.contains { (0x0600...0x06FF).contains($0.value) }, arabic.title)
        }
    }

    func testDefaultActivityShowsArabicText() throws {
        let seed = try XCTUnwrap(SeedLibrary.load().first { $0.title == "Movie Night" })
        let activity = Activity(title: seed.title, details: seed.description, category: seed.category, duration: seed.duration,
                                emoji: seed.emoji, instructions: seed.instructions, seedKey: seed.seedKey)
        XCTAssertEqual(activity.item(language: AppLanguage.english).title, "Movie Night")
        XCTAssertEqual(activity.item(language: AppLanguage.arabic).title, seed.ar?.title)
        XCTAssertEqual(activity.item(language: AppLanguage.arabic).instructions, seed.ar?.instructions)
    }

    func testUserEditsWinOverTranslations() throws {
        let seed = try XCTUnwrap(SeedLibrary.load().first)
        let activity = Activity(title: seed.title, details: seed.description, category: seed.category, duration: seed.duration,
                                emoji: seed.emoji, instructions: seed.instructions, seedKey: seed.seedKey)
        var draft = ActivityDraft(activity: activity)
        draft.title = "My Own Title"
        draft.apply(to: activity)
        XCTAssertTrue(activity.isUserEdited)
        XCTAssertEqual(activity.item(language: AppLanguage.arabic).title, "My Own Title")
    }

    func testCustomActivitiesAreNeverReplaced() {
        let activity = Activity(title: "رسم على الحجر", details: "", category: .atHome, duration: 20, emoji: "🪨")
        XCTAssertEqual(activity.item(language: AppLanguage.english).title, "رسم على الحجر")
    }
}
