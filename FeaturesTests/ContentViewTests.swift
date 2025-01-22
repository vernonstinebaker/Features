import XCTest
@testable import Features
import SwiftUI

final class ContentViewTests: XCTestCase {

    var document: FeaturesDocument!
    var appState: AppState!
    var contentView: ContentView!

    override func setUp() {
        super.setUp()
        document = FeaturesDocument()
        appState = document.appState
        contentView = ContentView(document: document)
         appState.setDocument(document)
    }

    override func tearDown() {
        document = nil
        appState = nil
        contentView = nil
        super.tearDown()
    }

    // MARK: - Root Node Creation Tests

    func testCreateProgramRootNode() {
        appState.createRootNode(rootNodeType: .program)
        XCTAssertEqual(appState.rootNode?.type, .program)
    }

    func testCreateProjectRootNode() {
        appState.createRootNode(rootNodeType: .project)
        XCTAssertEqual(appState.rootNode?.type, .project)
    }
}
