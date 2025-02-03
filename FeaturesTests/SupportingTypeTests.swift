import XCTest
@testable import Features

final class SupportingTypeTests: XCTestCase {
    
    var undoManager: UndoManager!
    
    override func setUp() {
        super.setUp()
         undoManager = UndoManager()
    }

    override func tearDown() {
        undoManager = nil
        super.tearDown()
    }
    
    // MARK: - Milestone Tests
    
    func testMilestoneInitialization() {
        let definition = MilestoneDefinition(name: "Test Milestone", effort: 10)
         let milestone = Milestone(definition: definition)
        XCTAssertEqual(milestone.definition, definition)
        XCTAssertEqual(milestone.status, .notStarted)
    }
    
    func testMilestoneStatus() {
        let definition = MilestoneDefinition(name: "Test Milestone", effort: 10)
        let milestone = Milestone(definition: definition)
         milestone.status = .complete
          XCTAssertEqual(milestone.status, .complete)
    }
    
     func testMilestoneOverdue() {
        let definition = MilestoneDefinition(name: "Test Milestone", effort: 10)
         let milestone = Milestone(definition: definition)
         milestone.planned = Calendar.current.date(byAdding: .day, value: -1, to: Date())
         XCTAssertTrue(milestone.isOverdue)
     }
    
    func testMilestonePlanned() {
        let definition = MilestoneDefinition(name: "Test Milestone", effort: 10)
        let plannedDate = Calendar.current.date(byAdding: .day, value: 7, to: Date())!
        let milestone = Milestone(definition: definition)
        milestone.planned = plannedDate
        XCTAssertEqual(milestone.planned, plannedDate)
    }
    
    func testMilestoneActual() {
        let definition = MilestoneDefinition(name: "Test Milestone", effort: 10)
        let actualDate = Calendar.current.date(byAdding: .day, value: 7, to: Date())!
        let milestone = Milestone(definition: definition)
        milestone.actual = actualDate
        XCTAssertEqual(milestone.actual, actualDate)
    }
    
    // MARK: - MilestoneDefinition Tests
    
     func testMilestoneDefinitionInitialization() {
           let milestoneDefinition = MilestoneDefinition(name: "Test Milestone", effort: 10)
         XCTAssertEqual(milestoneDefinition.name, "Test Milestone")
         XCTAssertEqual(milestoneDefinition.effort, 10)
     }
    
    func testMilestoneDefinitionDescription() {
        let milestoneDefinition = MilestoneDefinition(name: "Test Milestone", effort: 10)
        milestoneDefinition.description = "Test Description"
          XCTAssertEqual(milestoneDefinition.description, "Test Description")
    }
    
    
     // MARK: - Progress Tests
     
    func testProgressInitialization() {
        let progress = Progress(completed: 50)
         XCTAssertEqual(progress.completed, 50)
     }
     
    func testProgressMilestones() {
        let definition = MilestoneDefinition(name: "Test Milestone", effort: 10)
         let milestone = Milestone(definition: definition)
        let progress = Progress(milestones: [milestone])
         XCTAssertEqual(progress.milestones?.first, milestone)
     }
    
      func testUpdateProgress() {
        let definition = MilestoneDefinition(name: "Test Milestone", effort: 10)
          let milestone = Milestone(definition: definition, status: .complete)
          let progress = Progress(milestones: [milestone])
          progress.updateProgress(withDefinitions: [definition])
          XCTAssertEqual(progress.completed, 1)
      }

    // MARK: - FeatureStatus Tests
    
    func testFeatureStatusComplete() {
        XCTAssertTrue(FeatureStatus.complete.isComplete)
        XCTAssertFalse(FeatureStatus.notStarted.isComplete)
    }
    
    func testFeatureStatusActive() {
        XCTAssertTrue(FeatureStatus.inProgress.isActive)
          XCTAssertFalse(FeatureStatus.complete.isActive)
    }
    
    func testFeatureStatusCanProgress() {
        XCTAssertTrue(FeatureStatus.notStarted.canProgress)
        XCTAssertTrue(FeatureStatus.blocked.canProgress)
        XCTAssertTrue(FeatureStatus.deferred.canProgress)
         XCTAssertFalse(FeatureStatus.complete.canProgress)
         XCTAssertFalse(FeatureStatus.inProgress.canProgress)
         XCTAssertFalse(FeatureStatus.attention.canProgress)
         XCTAssertFalse(FeatureStatus.inactive.canProgress)
    }
    
    
    // MARK: - RootNode Tests
    
    func testRootNodeProgram() {
        let program = Program(name: "Test Program")
         let rootNode = RootNode.program(program)
        
         switch rootNode {
            case .program(let node):
                XCTAssertEqual(node.name, "Test Program")
           case .project:
               XCTFail("Expected a Program root node")
          }
    }
    
    func testRootNodeProject() {
        let project = Project(name: "Test Project")
         let rootNode = RootNode.project(project)
        
         switch rootNode {
            case .project(let node):
                 XCTAssertEqual(node.name, "Test Project")
             case .program:
                XCTFail("Expected a Project root node")
          }
    }
    
    // MARK: - NodeType Tests
    
    func testNodeTypeAllowedChildTypes() {
        XCTAssertEqual(NodeType.program.allowedChildTypes, [.project])
        XCTAssertEqual(NodeType.project.allowedChildTypes, [.aspect])
        XCTAssertEqual(NodeType.aspect.allowedChildTypes, [.subject])
        XCTAssertEqual(NodeType.subject.allowedChildTypes, [.activity])
        XCTAssertEqual(NodeType.activity.allowedChildTypes, [.feature])
        XCTAssertEqual(NodeType.feature.allowedChildTypes, [])
    }
    
    func testNodeTypeCanBeRoot() {
           XCTAssertTrue(NodeType.program.canBeRoot)
           XCTAssertTrue(NodeType.project.canBeRoot)
        XCTAssertFalse(NodeType.aspect.canBeRoot)
        XCTAssertFalse(NodeType.subject.canBeRoot)
        XCTAssertFalse(NodeType.activity.canBeRoot)
         XCTAssertFalse(NodeType.feature.canBeRoot)
    }
}
