import XCTest
@testable import Features
import SwiftUI

final class ContentViewTests: XCTestCase {

    var document: FeaturesDocument!
    var contentView: ContentView!

    override func setUp() {
        super.setUp()
        document = FeaturesDocument()
        contentView = ContentView(document: document)
    }

    override func tearDown() {
        document = nil
        contentView = nil
        super.tearDown()
    }

    // MARK: - Root Node Creation Tests

    func testCreateProgramRootNode() {
        contentView.document.createRootNode(rootNodeType: .program)
        XCTAssertEqual(contentView.document.rootNode?.type, .program)
    }

    func testCreateProjectRootNode() {
        contentView.document.createRootNode(rootNodeType: .project)
        XCTAssertEqual(contentView.document.rootNode?.type, .project)
    }
}
