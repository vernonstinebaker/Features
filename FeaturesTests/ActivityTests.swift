import XCTest
@testable import Features

final class ActivityTests: XCTestCase {

    var activity: Activity!
    var feature: Feature!
    var undoManager: UndoManager!

    override func setUp() {
        super.setUp()
        activity = Activity(name: "Test Activity")
        feature = Feature(name: "Test Feature")
         undoManager = UndoManager()
    }

    override func tearDown() {
        activity = nil
        feature = nil
        undoManager = nil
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
        let milestone = Milestone(definition: MilestoneDefinition(name: "Milestone", effort: 10), status: .complete)
          feature.milestones = [milestone]
         
        let aspect = Aspect(name: "Test Aspect")
         aspect.info = AspectInfo()
         aspect.info?.milestoneDefinitions = [MilestoneDefinition(name: "Milestone", effort: 10)]
    
         let subject = Subject(name: "Subject")
         let project = Project(name: "Project")
         let program = Program(name: "Program")
        
         subject.addChild(activity)
        aspect.addChild(subject)
        project.addChild(aspect)
        program.addChild(project)
        
        activity.addChild(feature)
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
          let targetDate =  Calendar.current.date(byAdding: .day, value: 7, to: Date())!
          activity.target = DateFormatter.iso8601.string(from: targetDate)
          XCTAssertEqual(DateFormatter.iso8601.string(from: activity.target.flatMap { DateFormatter.iso8601.date(from: $0) } ?? Date()), DateFormatter.iso8601.string(from: targetDate))
    }
    
    func testInitials() {
        activity.initials = "VS"
        XCTAssertEqual(activity.initials, "VS")
    }
}
