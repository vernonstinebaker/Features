#if canImport(XMLCoder)
import XCTest
@testable import Features

final class FDDISampleDecodingTests: XCTestCase {
    func testDecodeAllSampleFDDIFiles() throws {
        let fm = FileManager.default
        let samplesDir = URL(fileURLWithPath: "Features/FDDISamples")
        XCTAssertTrue(fm.fileExists(atPath: samplesDir.path), "Samples directory missing: \(samplesDir.path)")
        let files = try fm.contentsOfDirectory(at: samplesDir, includingPropertiesForKeys: nil)
            .filter { $0.pathExtension.lowercased() == "fddi" }
            .sorted { $0.lastPathComponent < $1.lastPathComponent }
        XCTAssertFalse(files.isEmpty, "No .fddi sample files found")
        var failures: [String] = []
        for file in files {
            do {
                let data = try Data(contentsOf: file)
                let program = try FDDIXMLMapper.decode(data: data)
                // Basic sanity checks
                XCTAssertNotNil(program.rootNodeTypeDescription, "Decoded program should describe its root")
                // Count total projects
                let projectCount = program.projects.count
                if projectCount == 0 { XCTFail("No projects decoded in \(file.lastPathComponent)") }
            } catch {
                failures.append("\(file.lastPathComponent): \(error)")
            }
        }
        if !failures.isEmpty {
            XCTFail("Decoding failures (\(failures.count)):\n" + failures.joined(separator: "\n"))
        }
    }
}

private extension Program {
    var rootNodeTypeDescription: String { return "Program(projects: \(projects.count))" }
}
#endif
