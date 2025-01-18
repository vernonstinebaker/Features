import XCTest
@testable import Features

final class ActivityTests: XCTestCase {

    var activity: Activity!
    var feature: Feature!

    override func setUp() {
        super.setUp()
        activity = Activity(name: "Test Activity")
        feature = Feature(name: "Test Feature")
    }

    override func tearDown() {
        activity = nil
        feature = nil
        super.tearDown()
    }

    // MARK: - Feature Management Tests

    func testAddFeature() {
        activity.addChild(feature)
        XCTAssertEqual(activity.features?.count, 1)
        XCTAssertEqual(activity.features?.first?.name, "Test Feature")
    }

    func testRemoveFeature() {
        activity.addChild(feature)
        activity.removeChild(feature)
        XCTAssertTrue(activity.features?.isEmpty ?? true)
    }

    // MARK: - Progress Calculation Tests

    func testCalculateProgress() {
        let milestone = Milestone(definition: MilestoneDefinition(name: "Milestone", effort: 10))
        feature.milestones = [milestone]
        activity.addChild(feature)

        let progress = activity.calculateProgress()
        XCTAssertNotNil(progress)
        XCTAssertEqual(progress?.completed, 0)
        XCTAssertEqual(progress?.total, 10)
    }
}
