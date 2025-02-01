import XCTest
@testable import Features

final class ProgramTests: XCTestCase {

    var program: Program!
    var project: Project!
    var aspect: Aspect!
    var subject: Subject!
    var activity: Activity!
     var feature: Feature!
    var milestoneDefinition: MilestoneDefinition!
    var undoManager: UndoManager!

    override func setUp() {
        super.setUp()
        program = Program(name: "Test Program")
         program.projects = []
        project = Project(name: "Test Project")
           aspect = Aspect(name: "Test Aspect")
            subject = Subject(name: "Test Subject")
            activity = Activity(name: "Test Activity")
           feature = Feature(name: "Test Feature")
            milestoneDefinition = MilestoneDefinition(name: "Milestone", effort: 10)
        
          aspect.info = AspectInfo()
         aspect.info?.milestoneDefinitions = [milestoneDefinition]
        
           feature.milestones = [Milestone(definition: milestoneDefinition, status: .complete)]
          activity.addChild(feature)
           subject.addChild(activity)
         aspect.addChild(subject)
       project.addChild(aspect)
          program.addChild(project)
        undoManager = UndoManager()
    }

    override func tearDown() {
        program = nil
        project = nil
         aspect = nil
         subject = nil
        activity = nil
        feature = nil
        milestoneDefinition = nil
        undoManager = nil
        super.tearDown()
    }

    // MARK: - Project Management Tests

    func testAddProject() {
        XCTAssertEqual(program.children.count, 1)
         XCTAssertEqual(program.children.first?.name, "Test Project")
    }

    func testRemoveProject() {
        program.removeChild(project)
        XCTAssertTrue(program.children.isEmpty)
    }

    // MARK: - Progress Calculation Tests

     func testCalculateProgress() {
        feature.calculateProgress()
        program.calculateProgress()
        XCTAssertNotNil(program.progress)
        if let progress = program.progress {
            XCTAssertEqual(progress.completed, 10)
        } else {
            XCTFail("Progress should not be nil")
        }
     }
    
    // MARK: - Property Tests
    
    func testProjects() {
        XCTAssertEqual(program.children.count, 1)
         XCTAssertEqual(program.children.first?.name, "Test Project")
    }
}
