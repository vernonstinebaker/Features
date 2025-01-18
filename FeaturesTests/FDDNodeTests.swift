import XCTest
@testable import Features

final class FDDNodeTests: XCTestCase {

    var rootNode: FDDNode!
    var childNode: FDDNode!

    override func setUp() {
        super.setUp()
        rootNode = FDDNode(name: "Root", type: .program)
        childNode = FDDNode(name: "Child", type: .project)
    }

    override func tearDown() {
        rootNode = nil
        childNode = nil
        super.tearDown()
    }

    // MARK: - Initialization Tests

    func testFDDNodeInitialization() {
        XCTAssertEqual(rootNode.name, "Root")
        XCTAssertEqual(rootNode.type, .program)
        XCTAssertTrue(rootNode.children.isEmpty)
        XCTAssertNil(rootNode.parent)
    }

    // MARK: - Child Management Tests

    func testAddChild() {
        rootNode.addChild(childNode)
        XCTAssertEqual(rootNode.children.count, 1)
        XCTAssertEqual(rootNode.children.first?.name, "Child")
        XCTAssertEqual(childNode.parent?.name, "Root")
    }

    func testRemoveChild() {
        rootNode.addChild(childNode)
        rootNode.removeChild(childNode)
        XCTAssertTrue(rootNode.children.isEmpty)
        XCTAssertNil(childNode.parent)
    }

    // MARK: - Progress Calculation Tests

    func testCalculateProgress() {
        let featureNode = Feature(name: "Feature")
        let milestone = Milestone(definition: MilestoneDefinition(name: "Milestone", effort: 10))
        featureNode.milestones = [milestone]

        childNode.addChild(featureNode)
        rootNode.addChild(childNode)

        let progress = rootNode.calculateProgress()
        XCTAssertNotNil(progress)
        XCTAssertEqual(progress?.completed, 0)
        XCTAssertEqual(progress?.total, 10)
    }

    func testInvalidateProgress() {
        rootNode.invalidateProgress()
        XCTAssertTrue(rootNode.shouldRecalculateProgress)
    }

    // MARK: - Polymorphic Decoding Tests

    func testDecodePolymorphic() throws {
        let json = """
        {
            "id": "\(UUID().uuidString)",
            "name": "Test Node",
            "type": "Program",
            "children": []
        }
        """.data(using: .utf8)!

        let node = try FDDNode.decodePolymorphic(from: json)
        XCTAssertEqual(node.name, "Test Node")
        XCTAssertEqual(node.type, .program)
    }
}
