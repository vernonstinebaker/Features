import XCTest
@testable import Features
import UniformTypeIdentifiers

final class FeaturesDocumentTests: XCTestCase {

    var document: FeaturesDocument!

    override func setUp() {
        super.setUp()
        document = FeaturesDocument()
    }

    override func tearDown() {
        document = nil
        super.tearDown()
    }

    // MARK: - Root Node Creation Tests

    func testCreateRootNode() {
        document.createRootNode(rootNodeType: .program)
        XCTAssertNotNil(document.rootNode)
        XCTAssertEqual(document.rootNode?.type, .program)
    }

    func testCreateRootNodeWithInvalidType() {
        // This should throw an error or handle invalid types gracefully
        document.createRootNode(rootNodeType: .feature)
        XCTAssertNil(document.rootNode)
    }

    // MARK: - File Handling Tests

    func testSnapshot() throws {
        document.createRootNode(rootNodeType: .program)
        let snapshot = try document.snapshot(contentType: .featuresDocument)
        XCTAssertEqual(snapshot.name, "New Program")
    }

    func testFileWrapper() throws {
        document.createRootNode(rootNodeType: .program)
        let snapshot = try document.snapshot(contentType: .featuresDocument)
        let fileWrapper = try document.fileWrapper(snapshot: snapshot, configuration: WriteConfiguration())
        XCTAssertNotNil(fileWrapper.regularFileContents)
    }

    func testDecodeFromFile() throws {
        let json = """
        {
            "id": "\(UUID().uuidString)",
            "name": "Test Program",
            "type": "Program",
            "children": []
        }
        """.data(using: .utf8)!

        let fileWrapper = FileWrapper(regularFileWithContents: json)
        let configuration = ReadConfiguration(file: fileWrapper)
        let decodedDocument = try FeaturesDocument(configuration: configuration)
        XCTAssertEqual(decodedDocument.rootNode?.name, "Test Program")
    }
}
