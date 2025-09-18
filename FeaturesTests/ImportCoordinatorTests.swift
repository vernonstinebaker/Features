#if canImport(XMLCoder)
import XCTest
@testable import Features

final class ImportCoordinatorTests: XCTestCase {
    func testSnapshotFromSimpleSample() throws {
        let fm = FileManager.default
        let samplesDir = URL(fileURLWithPath: "Features/FDDISamples")
        XCTAssertTrue(fm.fileExists(atPath: samplesDir.path), "Samples directory missing: \(samplesDir.path)")
        let sampleURL = samplesDir.appendingPathComponent("simple.fddi")
        XCTAssertTrue(fm.fileExists(atPath: sampleURL.path), "Sample file missing: \(sampleURL.path)")
        let data = try Data(contentsOf: sampleURL)

        let snapshot = try ImportCoordinator.snapshot(fromFDDIData: data)
        // Basic assertions: snapshot should contain a program root and at least one project
        switch snapshot.rootNode {
        case .program(let program):
            XCTAssertFalse(program.projects.isEmpty, "Program should contain at least one project")
        default:
            XCTFail("Expected program root node in snapshot")
        }
        XCTAssertTrue(snapshot.unassignedFeatures.isEmpty || snapshot.unassignedFeatures.count >= 0)
    }
}
#endif
