import XCTest
@testable import Features

final class AspectTests: XCTestCase {

    var aspect: Aspect!
    var subject: Subject!
    var undoManager: UndoManager!

    override func setUp() {
        super.setUp()
        aspect = Aspect(name: "Test Aspect")
        subject = Subject(name: "Test Subject")
         undoManager = UndoManager()
    }

    override func tearDown() {
        aspect = nil
        subject = nil
        undoManager = nil
        super.tearDown()
    }

    // MARK: - Subject Management Tests

    func testAddSubject() {
        aspect.addChild(subject)
        XCTAssertEqual(aspect.subjects.count, 1)
        XCTAssertEqual(aspect.subjects.first?.name, "Test Subject")
    }

    // MARK: - Milestone Definition Tests

    func testAddDefaultMilestones() {
        aspect.info = AspectInfo()
          aspect.info?.milestoneDefinitions = MilestoneDefinition.defaultMilestones
        XCTAssertEqual(aspect.info?.milestoneDefinitions?.count, 6)
    }
    
    // MARK: - Property Tests
    
     func testSubjects() {
         aspect.addChild(subject)
         XCTAssertEqual(aspect.children.count, 1)
         XCTAssertEqual(aspect.children.first?.name, "Test Subject")
     }
    
    func testInfo() {
        let info = AspectInfo()
        aspect.info = info
        XCTAssertEqual(aspect.info, info)
    }
}
