import XCTest
@testable import PickForMe

final class ActivityDraftTests: XCTestCase {
    private func validDraft() -> ActivityDraft {
        var draft = ActivityDraft()
        draft.title = "  Paint a Rock  "
        draft.emoji = "🪨"
        draft.duration = 20
        draft.instructions = ["Find a smooth rock", "  ", "Paint it"]
        draft.requiredItemsText = "Rock, Paint ,, Brush"
        return draft
    }

    func testValidDraftHasNoErrors() {
        XCTAssertTrue(validDraft().isValid())
    }

    func testCleansInput() {
        let draft = validDraft()
        XCTAssertEqual(draft.trimmedTitle, "Paint a Rock")
        XCTAssertEqual(draft.cleanInstructions, ["Find a smooth rock", "Paint it"])
        XCTAssertEqual(draft.cleanRequiredItems, ["Rock", "Paint", "Brush"])
    }

    func testRequiresName() {
        var draft = validDraft()
        draft.title = "   "
        XCTAssertFalse(draft.isValid())
    }

    func testRejectsDuplicateNames() {
        XCTAssertFalse(validDraft().isValid(existingTitles: ["paint a rock"]))
    }

    func testRequiresSingleEmoji() {
        var draft = validDraft()
        draft.emoji = "A"
        XCTAssertFalse(draft.isValid())
        draft.emoji = "🎨🎨"
        XCTAssertFalse(draft.isValid())
        draft.emoji = "👩‍🍳"
        XCTAssertTrue(draft.isValid())
    }

    func testRequiresAStep() {
        var draft = validDraft()
        draft.instructions = ["", " "]
        XCTAssertFalse(draft.isValid())
    }

    func testDurationRange() {
        var draft = validDraft()
        draft.duration = 0
        XCTAssertFalse(draft.isValid())
        draft.duration = 601
        XCTAssertFalse(draft.isValid())
    }

    func testMakeActivityAppliesCleanValues() {
        let activity = validDraft().makeActivity()
        XCTAssertEqual(activity.title, "Paint a Rock")
        XCTAssertEqual(activity.instructions.count, 2)
        XCTAssertTrue(activity.isCustom)
        XCTAssertTrue(activity.isEnabled)
    }
}
