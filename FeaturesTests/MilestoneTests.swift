import XCTest
@testable import Features

final class MilestoneTests: XCTestCase {

    var milestone: Milestone!
    var milestoneDefinition: MilestoneDefinition!

    override func setUp() {
        super.setUp()
        milestoneDefinition = MilestoneDefinition(name: "Test Milestone", effort: 10)
        milestone = Milestone(definition: milestoneDefinition)
    }

    override func tearDown() {
        milestone = nil
        milestoneDefinition = nil
        super.tearDown()
    }

    // MARK: - Initialization Tests

    func testMilestoneInitialization() {
        XCTAssertEqual(milestone.definition?.name, "Test Milestone")
        XCTAssertEqual(milestone.status, .notstarted)
    }

    // MARK: - Status Tests

    func testMarkMilestoneComplete() {
        milestone.status = .complete
        XCTAssertEqual(milestone.status, .complete)
    }

    // MARK: - Overdue Tests

    func testIsOverdue() {
        milestone.planned = Calendar.current.date(byAdding: .day, value: -1, to: Date())
        XCTAssertTrue(milestone.isOverdue)
    }
}
