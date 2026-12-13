import XCTest
@testable import PickForMe

final class SeedLibraryTests: XCTestCase {
    func testBundledLibraryHasAtLeast150ActivitiesPerCategory() throws {
        let seeds = try SeedLibrary.load()
        let atHome = seeds.filter { $0.category == .atHome }
        let goOut = seeds.filter { $0.category == .goOut }
        XCTAssertGreaterThanOrEqual(atHome.count, 150)
        XCTAssertGreaterThanOrEqual(goOut.count, 150)
    }

    func testSeedsAreCompleteAndUnique() throws {
        let seeds = try SeedLibrary.load()
        XCTAssertEqual(Set(seeds.map(\.seedKey)).count, seeds.count, "Seed keys must be unique")
        for seed in seeds {
            XCTAssertFalse(seed.title.isEmpty)
            XCTAssertFalse(seed.emoji.isEmpty, "\(seed.title) needs an emoji")
            XCTAssertGreaterThan(seed.duration, 0)
            XCTAssertFalse(seed.instructions.isEmpty, "\(seed.title) needs instructions")
        }
    }

    func testSpecActivitiesArePresent() throws {
        let titles = Set(try SeedLibrary.load().map(\.title))
        for title in ["Movie Night", "Bake Something", "Visit a New Cafe", "Go Stargazing"] {
            XCTAssertTrue(titles.contains(title), "Missing \(title)")
        }
    }
}
