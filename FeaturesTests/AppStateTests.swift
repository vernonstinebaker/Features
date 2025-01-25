import XCTest
import Combine
@testable import Features

final class AppStateTests: XCTestCase {

    var appState: AppState!
    var document: FeaturesDocument!
    var cancellables: Set<AnyCancellable>!

    override func setUp() {
        super.setUp()
        document = FeaturesDocument()
        appState = document.appState
        cancellables = []
    }

    override func tearDown() {
        appState = nil
        document = nil
        cancellables = nil
        super.tearDown()
    }
    
    func testSetDocument() {
         let expectation = XCTestExpectation(description: "Document set")
        
        appState.setDocument(document)
        
        DispatchQueue.main.async {
            XCTAssertNil(self.appState.rootNode)
            expectation.fulfill()
        }
        wait(for: [expectation], timeout: 1.0)
    }
    
    func testSelectNode() {
        let rootNode = Program(name: "Root")
        appState.rootNode = rootNode
        appState.setDocument(document)

        appState.selectNode(node: rootNode)
        XCTAssertEqual(appState.selectedNode, rootNode)
    }

     func testAddChild() {
         let rootNode = Program(name: "Root")
         appState.rootNode = rootNode
         appState.setDocument(document)
        
         appState.addChild(to: rootNode, ofType: .project)
          XCTAssertEqual(rootNode.children.count, 1)
         XCTAssertEqual(appState.selectedNode?.name, "New Project")
    }

    func testDeleteNode() {
        let rootNode = Program(name: "Root")
        appState.rootNode = rootNode
        let childNode = Project(name: "Child")
        rootNode.addChild(childNode)
        appState.setDocument(document)
        appState.selectNode(node: childNode)

        appState.deleteNode(node: childNode)
        XCTAssertTrue(rootNode.children.isEmpty)
         XCTAssertEqual(appState.selectedNode, rootNode)
    }
    
    func testSetTab() {
        appState.setTab(1)
        XCTAssertEqual(appState.selectedTab, 1)
        appState.setDocument(document)
    }
    
    func testLoad() {
        let rootNode = Program(name: "Root")
        document.appState.rootNode = rootNode
         appState.setDocument(document)
        let expectation = XCTestExpectation(description: "Load")
        
       appState.load()
        DispatchQueue.main.async {
          XCTAssertEqual(self.appState.rootNode?.name, "Root")
            expectation.fulfill()
        }
        wait(for: [expectation], timeout: 1.0)
    }
    
    func testUpdateSelectedNode() {
        let rootNode = Program(name: "Root")
        let childNode = Project(name: "Child")
        rootNode.addChild(childNode)
        appState.rootNode = rootNode
        appState.setDocument(document)
        appState.selectNode(node: childNode)
         XCTAssertEqual(appState.selectedNode, childNode)
        
        appState.selectNode(node: nil)
         XCTAssertNil(appState.selectedNode)
    }
    
    func testFindNode() {
          let rootNode = Program(name: "Root")
        let childNode = Project(name: "Child")
        rootNode.addChild(childNode)
          appState.rootNode = rootNode
         appState.setDocument(document)
          
        let foundNode = appState.findNode(with: childNode.id, in: rootNode)
        XCTAssertEqual(foundNode, childNode)
        
        let notFoundNode = appState.findNode(with: UUID(), in: rootNode)
        XCTAssertNil(notFoundNode)
    }
    
   func testAppStateSubscriber() {
        let expectation = XCTestExpectation(description: "Subscriber updated")
    
        let rootNode = Program(name: "Root")
        document.appState.rootNode = rootNode
    
        let childNode = Project(name: "Child")
        document.appState.rootNode?.addChild(childNode)
        appState.setDocument(document)
        
        //Use a sink to test
        appState.$rootNode
            .dropFirst()
           .sink { updatedRootNode in
                XCTAssertEqual(updatedRootNode?.children.first?.name, "Child")
              expectation.fulfill()
          }
           .store(in: &cancellables)
    
    
       DispatchQueue.main.asyncAfter(deadline: .now() + 0.1) {
            self.document?.appState.objectWillChange.send()
        }
         wait(for: [expectation], timeout: 1.0)
     }

    
    func testUnassignedFeaturesSubscriber() {
         let expectation = XCTestExpectation(description: "Unassigned Feature Subscriber")
        
        let feature = Feature(name: "Test Feature")
         document.unassignedFeatures.append(feature)
        appState.setDocument(document)

        document.$unassignedFeatures
           .dropFirst()
           .sink { updatedFeatures in
              XCTAssertEqual(updatedFeatures.first?.name, "Test Feature")
               expectation.fulfill()
            }
           .store(in: &cancellables)
        
         DispatchQueue.main.asyncAfter(deadline: .now() + 0.1) {
             self.document.unassignedFeatures.append(Feature(name: "New Feature"))
         }
          wait(for: [expectation], timeout: 1.0)
    }
}
