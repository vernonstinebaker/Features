import XCTest
@testable import Features

final class AspectTests: XCTestCase {

    var aspect: Aspect!
    var subject: Subject!

    override func setUp() {
        super.setUp()
        aspect = Aspect(name: "Test Aspect")
        subject = Subject(name: "Test Subject")
    }

    override func tearDown() {
        aspect = nil
        subject = nil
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
        aspect.info?.addDefaultMilestones()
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
