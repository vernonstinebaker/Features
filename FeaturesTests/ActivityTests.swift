import XCTest
@testable import Features

final class ActivityTests: XCTestCase {
    var activity: Activity!
    var feature: Feature!
    var undoManager: UndoManager!
    var milestoneDefinition: MilestoneDefinition!
    var aspect: Aspect!
    var subject: Subject!
    var project: Project!
    var program: Program!

    override func setUp() {
        super.setUp()
        activity = Activity(name: "Test Activity")
        feature = Feature(name: "Test Feature")
        undoManager = UndoManager()
        milestoneDefinition = MilestoneDefinition(name: "Milestone", effort: 10)
        aspect = Aspect(name: "Test Aspect")
        aspect.info = AspectInfo()
        aspect.info?.milestoneDefinitions = [milestoneDefinition]
        subject = Subject(name: "Test Subject")
        project = Project(name: "Test Project")
        program = Program(name: "Test Program")
        
        subject.addChild(activity)
        aspect.addChild(subject)
        project.addChild(aspect)
        program.addChild(project)
        activity.addChild(feature)
    }

    override func tearDown() {
        activity = nil
        feature = nil
        undoManager = nil
        milestoneDefinition = nil
        aspect = nil
        subject = nil
        project = nil
        program = nil
        super.tearDown()
    }

    // MARK: - Feature Management Tests

    func testAddFeature() {
        let localActivity = Activity(name: "Test Activity")
        let localFeature = Feature(name: "Test Feature")
        localActivity.addChild(localFeature)
        XCTAssertEqual(localActivity.features?.count, 1)
        XCTAssertEqual(localActivity.features?.first?.name, "Test Feature")
    }

    func testRemoveFeature() {
        let localActivity = Activity(name: "Test Activity")
        let localFeature = Feature(name: "Test Feature")
        localActivity.addChild(localFeature)
        localActivity.removeChild(localFeature)
        XCTAssertEqual(localActivity.features?.count, 0)
    }

    // MARK: - Progress Calculation Tests

    func testCalculateProgress() {
        let milestone = Milestone(definition: milestoneDefinition, status: .complete)
        feature.milestones = [milestone]
        feature.calculateProgress()
        activity.calculateProgress()
        XCTAssertNotNil(activity.progress)
        if let progress = activity.progress {
            XCTAssertEqual(progress.completed, 10)
        } else {
            XCTFail("Progress should not be nil")
        }
    }
    
    // MARK: - Property Tests
    
    func testStatus() {
        activity.status = .complete
        XCTAssertEqual(activity.status, .complete)
    }
    
    func testTarget() {
        let targetDate = Calendar.current.date(byAdding: .day, value: 7, to: Date())!
        activity.target = DateUtils.string(from: targetDate) // Updated
        XCTAssertEqual(DateUtils.string(from: activity.target.flatMap { DateUtils.date(from: $0) } ?? Date()), DateUtils.string(from: targetDate)) // Updated
    }
    
    func testInitials() {
        activity.initials = "VS"
        XCTAssertEqual(activity.initials, "VS")
    }
}
