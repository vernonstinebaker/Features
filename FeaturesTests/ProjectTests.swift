import XCTest
@testable import Features

final class ProjectTests: XCTestCase {

    var project: Project!
    var workPackage: WorkPackage!
    var feature: Feature!

    override func setUp() {
        super.setUp()
        project = Project(name: "Test Project")
        workPackage = WorkPackage(name: "Test Work Package", initials: "TW", featureSeqs: [])
        feature = Feature(name: "Test Feature")
    }

    override func tearDown() {
        project = nil
        workPackage = nil
        feature = nil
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
        XCTAssertTrue(project.workPackages?.isEmpty ?? false)
    }

    // MARK: - Feature Management Tests

    func testAddFeature() {
        project.addFeature(feature)
        XCTAssertEqual(project.features?.count, 1)
        XCTAssertEqual(project.features?.first?.name, "Test Feature")
    }

    func testDeleteFeature() {
        project.addFeature(feature)
        project.deleteFeature(at: 0)
        XCTAssertTrue(project.features?.isEmpty ?? false)
    }
}
