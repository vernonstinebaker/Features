import XCTest
@testable import Features

final class WorkPackageTests: XCTestCase {

    var workPackage: WorkPackage!

    override func setUp() {
        super.setUp()
        let featureIds = [UUID(), UUID(), UUID()]
        workPackage = WorkPackage(name: "Test Work Package", initials: "TW", featureSeqs: featureIds)
    }

    override func tearDown() {
        workPackage = nil
        super.tearDown()
    }
}
