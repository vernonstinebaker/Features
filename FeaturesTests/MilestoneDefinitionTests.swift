import XCTest
@testable import Features

final class MilestoneDefinitionTests: XCTestCase {

    var milestoneDefinition: MilestoneDefinition!

    override func setUp() {
        super.setUp()
        milestoneDefinition = MilestoneDefinition(name: "Test Milestone", effort: 10)
    }

    override func tearDown() {
        milestoneDefinition = nil
        super.tearDown()
    }

    // MARK: - Initialization Tests

    func testMilestoneDefinitionInitialization() {
        XCTAssertEqual(milestoneDefinition.name, "Test Milestone")
        XCTAssertEqual(milestoneDefinition.effort, 10)
    }

    // MARK: - Equatable Tests

    func testEquatable() {
        let anotherMilestoneDefinition = MilestoneDefinition(name: "Test Milestone", effort: 10)
        XCTAssertEqual(milestoneDefinition, anotherMilestoneDefinition)
    }

    // MARK: - Hashable Tests

    func testHashable() {
        let set = Set([milestoneDefinition])
        XCTAssertTrue(set.contains(milestoneDefinition))
    }
}
