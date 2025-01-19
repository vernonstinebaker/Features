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
         let anotherWorkPackage = workPackage
        XCTAssertEqual(workPackage, anotherWorkPackage)
        
       let differentWorkPackage = WorkPackage(name: "Different", initials: "TW", featureSeqs: [1,2,3])
        XCTAssertNotEqual(workPackage, differentWorkPackage)
    }

    // MARK: - Hashable Tests

     func testHashable() {
        let workPackage1 = WorkPackage(name: "Test 1", initials: "TW", featureSeqs: [1, 2, 3], id: UUID())
         let workPackage2 = WorkPackage(name: "Test 2", initials: "TW", featureSeqs: [1, 2, 3], id: UUID())
         let workPackage3 = WorkPackage(name: "Test 3", initials: "TW", featureSeqs: [1, 2, 3], id: UUID())

         let set = Set([workPackage1, workPackage2, workPackage3])
         XCTAssertTrue(set.contains(workPackage1))
          XCTAssertTrue(set.contains(workPackage2))
          XCTAssertTrue(set.contains(workPackage3))
     }

     // MARK: - Codable Tests
    
    func testCodable() throws {
            let encoder = JSONEncoder()
            let decoder = JSONDecoder()
        
            let data = try encoder.encode(workPackage)
            let decodedWorkPackage = try decoder.decode(WorkPackage.self, from: data)
        
            XCTAssertEqual(workPackage, decodedWorkPackage)
        }

    func testWorkPackageWithNilInitializers() throws {
        let workPackageWithNilInitials = WorkPackage(name: "Test Work Package", featureSeqs: [1, 2, 3])
          XCTAssertNil(workPackageWithNilInitials.initials)
           let encoder = JSONEncoder()
           let decoder = JSONDecoder()
       
           let data = try encoder.encode(workPackageWithNilInitials)
           let decodedWorkPackage = try decoder.decode(WorkPackage.self, from: data)
       
           XCTAssertEqual(workPackageWithNilInitials, decodedWorkPackage)
    }
}
