import XCTest
@testable import Features

final class WorkPackageTests: XCTestCase {

    var workPackage: WorkPackage!
    var featureIds: [UUID]!
    var undoManager: UndoManager!

    override func setUp() {
        super.setUp()
        featureIds = [UUID(), UUID(), UUID()]
        workPackage = WorkPackage(name: "Test Work Package", initials: "TW", featureSeqs: featureIds)
        undoManager = UndoManager()
    }

    override func tearDown() {
        workPackage = nil
        featureIds = nil
        undoManager = nil
        super.tearDown()
    }
    
    // MARK: - Property Tests
    
    func testName() {
           workPackage.name = "New Name"
           XCTAssertEqual(workPackage.name, "New Name")
    }
    
    func testInitials() {
          workPackage.initials = "XX"
           XCTAssertEqual(workPackage.initials, "XX")
    }
    
    func testFeatureSeqs() {
           let newFeatureIds = [UUID(), UUID()]
           workPackage.featureSeqs = newFeatureIds
         XCTAssertEqual(workPackage.featureSeqs, newFeatureIds)
     }
    
    func testProgress() {
        let progress = Progress(completed: 50)
        workPackage.progress = progress
        XCTAssertEqual(workPackage.progress, progress)
    }
}
