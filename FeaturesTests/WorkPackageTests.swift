import XCTest
@testable import Features

final class WorkPackageTests: XCTestCase {

    var workPackage: WorkPackage!

    override func setUp() {
        super.setUp()
        workPackage = WorkPackage(name: "Test Work Package", initials: "TW", featureSeqs: [1, 2, 3])
    }

    override func tearDown() {
        workPackage = nil
        super.tearDown()
    }

    // MARK: - Initialization Tests

    func testWorkPackageInitialization() {
        XCTAssertEqual(workPackage.name, "Test Work Package")
        XCTAssertEqual(workPackage.initials, "TW")
        XCTAssertEqual(workPackage.featureSeqs, [1, 2, 3])
    }

    // MARK: - Equatable Tests

    func testEquatable() {
        let anotherWorkPackage = WorkPackage(name: "Test Work Package", initials: "TW", featureSeqs: [1, 2, 3])
        XCTAssertEqual(workPackage, anotherWorkPackage)
    }

    // MARK: - Hashable Tests

    func testHashable() {
        let set = Set([workPackage])
        XCTAssertTrue(set.contains(workPackage))
    }
}
