import XCTest
@testable import Features

final class FeatureTests: XCTestCase {

    var feature: Feature!
    var milestoneDefinition: MilestoneDefinition!

    override func setUp() {
        super.setUp()
        feature = Feature(name: "Test Feature")
        milestoneDefinition = MilestoneDefinition(name: "Test Milestone", effort: 10)
    }

    override func tearDown() {
        feature = nil
        milestoneDefinition = nil
        super.tearDown()
    }

    // MARK: - Milestone Management Tests

    func testUpdateMilestones() {
        let aspect = Aspect(name: "Test Aspect")
        aspect.info = AspectInfo()
        aspect.info?.milestoneDefinitions = [milestoneDefinition]

        feature.updateMilestones()
        XCTAssertEqual(feature.milestones?.count, 1)
        XCTAssertEqual(feature.milestones?.first?.definition?.name, "Test Milestone")
    }

    func testMarkMilestoneComplete() {
        let milestone = Milestone(definition: milestoneDefinition)
        feature.milestones = [milestone]

        feature.markMilestoneComplete(at: 0, isComplete: true)
        XCTAssertEqual(feature.milestones?.first?.status, .complete)
    }

    // MARK: - Progress Calculation Tests

    func testCalculateProgress() {
        let milestone = Milestone(definition: milestoneDefinition, status: .complete)
        feature.milestones = [milestone]

        let progress = feature.calculateProgress()
        XCTAssertEqual(progress?.completed, 10)
        XCTAssertEqual(progress?.total, 10)
    }
}
