import XCTest
@testable import Features

final class MilestoneDefinitionTests: XCTestCase {

    var milestoneDefinition: MilestoneDefinition!

    override func setUp() {
        super.setUp()
    }

    override func tearDown() {
        milestoneDefinition = nil
        super.tearDown()
    }

    // MARK: - Initialization Tests

    func testMilestoneDefinitionInitialization() {
        milestoneDefinition = MilestoneDefinition(name: "Test Milestone", effort: 10)
        XCTAssertEqual(milestoneDefinition.name, "Test Milestone")
        XCTAssertEqual(milestoneDefinition.effort, 10)
    }

    // MARK: - Equatable Tests

    func testEquatable() {
        let id = UUID()
        milestoneDefinition = MilestoneDefinition(name: "Test Milestone", effort: 10, id: id)
        let anotherMilestoneDefinition = MilestoneDefinition(name: "Test Milestone", effort: 10, id: id)
        XCTAssertEqual(milestoneDefinition, anotherMilestoneDefinition)
    }

    // MARK: - Hashable Tests

    func testHashable() {
         let id = UUID()
         milestoneDefinition = MilestoneDefinition(name: "Test Milestone", effort: 10, id: id)
        let set = Set([milestoneDefinition])
        XCTAssertTrue(set.contains(milestoneDefinition))
    }
}
