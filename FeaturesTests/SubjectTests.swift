import XCTest
@testable import Features

final class SubjectTests: XCTestCase {

    var subject: Subject!
    var activity: Activity!
     var feature: Feature!
    var milestoneDefinition: MilestoneDefinition!
    var aspect: Aspect!
     var program: Program!
    var project: Project!

    override func setUp() {
        super.setUp()
        subject = Subject(name: "Test Subject")
         activity = Activity(name: "Test Activity")
        feature = Feature(name: "Test Feature")
        milestoneDefinition = MilestoneDefinition(name: "Milestone", effort: 10)
        
         aspect = Aspect(name: "Test Aspect")
         aspect.info = AspectInfo()
         aspect.info?.milestoneDefinitions = [milestoneDefinition]
    
          project = Project(name: "Project")
           program = Program(name: "Program")
        
           feature.milestones = [Milestone(definition: milestoneDefinition, status: .complete)]
          activity.addChild(feature)
        
          subject.addChild(activity)
         aspect.addChild(subject)
         project.addChild(aspect)
           program.addChild(project)
    }

    override func tearDown() {
        subject = nil
        activity = nil
        feature = nil
        milestoneDefinition = nil
         aspect = nil
        project = nil
        program = nil
        super.tearDown()
    }

    // MARK: - Activity Management Tests

    func testAddActivity() {
          XCTAssertEqual(subject.activities?.count, 1)
        XCTAssertEqual(subject.activities?.first?.name, "Test Activity")
    }

    func testRemoveActivity() {
        subject.removeChild(activity)
         XCTAssertTrue(subject.activities?.isEmpty ?? true)
    }

    // MARK: - Progress Calculation Tests

    func testCalculateProgress() {
        feature.invalidateProgress()
        let progress = subject.calculateProgress()
        XCTAssertNotNil(progress)
        XCTAssertEqual(progress?.completed, 10)
        XCTAssertEqual(progress?.total, 10)
    }
    
    // MARK: - Property Tests
    
    func testPrefix() {
          subject.prefix = "TS"
          XCTAssertEqual(subject.prefix, "TS")
      }
      
     func testActivities() {
          XCTAssertEqual(subject.children.count, 1)
        XCTAssertEqual(subject.children.first?.name, "Test Activity")
      }
}
