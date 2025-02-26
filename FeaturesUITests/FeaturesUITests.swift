import XCTest

final class FeaturesUITests: XCTestCase {
    private var app: XCUIApplication!
    
    override func setUpWithError() throws {
        continueAfterFailure = false
        app = XCUIApplication()
        app.launch()
    }
    
    override func tearDownWithError() throws {
        app.terminate()
        app = nil
    }
    
    @MainActor
    func testLaunch() throws {
        // Use the specific identifier instead of the title
        let newDocButton = app.buttons["NewDocumentButton"]
        XCTAssertTrue(newDocButton.waitForExistence(timeout: 5), "New Document button should appear")
        newDocButton.tap()
        
        let createRootNode = app.staticTexts["Create Root Node"]
        XCTAssertTrue(createRootNode.waitForExistence(timeout: 5), "Root node creation screen should appear")
    }
    
    @MainActor
    func testCreateProgramRootNode() throws {
        // Use the specific identifier instead of the title
        let newDocButton = app.buttons["NewDocumentButton"]
        XCTAssertTrue(newDocButton.waitForExistence(timeout: 5), "New Document button should appear")
        newDocButton.tap()
        
        let createRootNode = app.staticTexts["Create Root Node"]
        XCTAssertTrue(createRootNode.waitForExistence(timeout: 5), "Root node creation screen should appear")
        
        let programButton = app.buttons["ProgramButton"]
        XCTAssertTrue(programButton.waitForExistence(timeout: 5))
        programButton.tap()
        
        let programNode = app.staticTexts["New Program"]
        XCTAssertTrue(programNode.waitForExistence(timeout: 10), "TreeView should show 'New Program' node")
    }
    
    @MainActor
    func testAddProjectToProgram() throws {
        let newDocButton = app.buttons["NewDocumentButton"]
        XCTAssertTrue(newDocButton.waitForExistence(timeout: 5), "New Document button should appear")
        newDocButton.tap()
        
        let createRootNode = app.staticTexts["Create Root Node"]
        XCTAssertTrue(createRootNode.waitForExistence(timeout: 5), "Root node creation screen should appear")
        
        let programButton = app.buttons["ProgramButton"]
        XCTAssertTrue(programButton.waitForExistence(timeout: 5))
        programButton.tap()
        
        let programNode = app.staticTexts["New Program"]
        XCTAssertTrue(programNode.waitForExistence(timeout: 5))
        
        XCUIApplication().windows["Untitled"].buttons["plus.square"].click()
        let projectNode = app.staticTexts["New Project"]
        XCTAssertTrue(projectNode.waitForExistence(timeout: 5))
    }    
}
