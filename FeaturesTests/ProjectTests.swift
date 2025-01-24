import XCTest
@testable import Features

final class ProjectTests: XCTestCase {

    var project: Project!
    var workPackage: WorkPackage!
    var aspect: Aspect!
    var subject: Subject!
    var activity: Activity!


    override func setUp() {
        super.setUp()
        project = Project(name: "Test Project")
        workPackage = WorkPackage(name: "Test Work Package", initials: "TW", featureSeqs: [])
        
        aspect = Aspect(name: "Test Aspect")
        subject = Subject(name: "Test Subject")
        activity = Activity(name: "Test Activity")
        
        subject.addChild(activity)
        aspect.addChild(subject)
        project.addChild(aspect)
    }

    override func tearDown() {
        project = nil
        workPackage = nil
        aspect = nil
        subject = nil
        activity = nil
        super.tearDown()
    }

    // MARK: - Work Package Management Tests

    func testAddWorkPackage() {
        project.addWorkPackage(workPackage)
        XCTAssertEqual(project.workPackages?.count, 1)
        XCTAssertEqual(project.workPackages?.first?.name, "Test Work Package")
    }

    func testDeleteWorkPackage() {
        project.addWorkPackage(workPackage)
        project.deleteWorkPackage(at: 0)
        XCTAssertTrue(project.workPackages?.isEmpty ?? true)
    }
    
    // MARK: - Query Tests
    
    func testQueryActivities() {
        let activities = project.queryActivities()
        XCTAssertEqual(activities.count, 1)
          XCTAssertEqual(activities.first?.name, "Test Activity")
    }
    
    // MARK: - Property Tests
    
    func testAspects() {
         XCTAssertEqual(project.children.count, 1)
        XCTAssertEqual(project.children.first?.name, "Test Aspect")
    }
    
     func testWorkPackages() {
        project.addWorkPackage(workPackage)
         XCTAssertEqual(project.workPackages?.count, 1)
         XCTAssertEqual(project.workPackages?.first?.name, "Test Work Package")
     }
}
