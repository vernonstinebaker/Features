import XCTest
@testable import Features
import SwiftUI

final class ContentViewTests: XCTestCase {
    var document: FeaturesDocument!
    var uiState: UIState!
    var contentView: ContentView!

    override func setUp() {
        super.setUp()
        document = FeaturesDocument(nodeFactory: ConcreteFDDNodeFactory())
        uiState = UIState()
        contentView = ContentView(document: document)
        uiState.setupSubscriber(document: document)
    }

    override func tearDown() {
        document = nil
        uiState = nil
        contentView = nil
        super.tearDown()
    }

    func testCreateProgramRootNode() {
        document.createRootNode(rootNodeType: .program)
        XCTAssertEqual(document.rootNode?.type, .program)
        XCTAssertEqual(document.rootNode?.name, "New Program")
    }

    func testCreateProjectRootNode() {
        document.createRootNode(rootNodeType: .project)
        XCTAssertEqual(document.rootNode?.type, .project)
        XCTAssertEqual(document.rootNode?.name, "New Project")
    }
}
