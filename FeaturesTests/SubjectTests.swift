import XCTest
@testable import Features

final class SubjectTests: XCTestCase {

    var subject: Subject!
    var activity: Activity!

    override func setUp() {
        super.setUp()
        subject = Subject(name: "Test Subject")
        activity = Activity(name: "Test Activity")
    }

    override func tearDown() {
        subject = nil
        activity = nil
        super.tearDown()
    }

    // MARK: - Activity Management Tests

    func testAddActivity() {
        subject.addChild(activity)
        XCTAssertEqual(subject.activities?.count, 1)
        XCTAssertEqual(subject.activities?.first?.name, "Test Activity")
    }

    func testRemoveActivity() {
        subject.addChild(activity)
        subject.removeChild(activity)
        XCTAssertTrue(subject.activities?.isEmpty ?? true)
    }

    // MARK: - Progress Calculation Tests

    func testCalculateProgress() {
        let feature = Feature(name: "Test Feature")
        let milestone = Milestone(definition: MilestoneDefinition(name: "Milestone", effort: 10))
        feature.milestones = [milestone]
        activity.addChild(feature)
        subject.addChild(activity)

        let progress = subject.calculateProgress()
        XCTAssertNotNil(progress)
        XCTAssertEqual(progress?.completed, 0)
        XCTAssertEqual(progress?.total, 10)
    }
}
