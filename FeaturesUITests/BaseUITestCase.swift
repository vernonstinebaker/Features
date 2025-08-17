import XCTest

class BaseUITestCase: XCTestCase {
    var app: XCUIApplication!

    override func setUpWithError() throws {
        continueAfterFailure = false
        app = XCUIApplication()
        app.launch()
        
        app.typeKey("w", modifierFlags: [.command, .option])
        
        let newDocButton = app.buttons["NewDocumentButton"]
        if !newDocButton.waitForExistence(timeout: 5) {
            app.terminate()
            app.launch()
            XCTAssertTrue(newDocButton.waitForExistence(timeout: 5), "New Document dialog failed to appear after relaunch")
        }
    }
    
    override func tearDownWithError() throws {
        app.terminate()
        app = nil
    }
    
    func createProgramRoot() throws {
        let newDocButton = app.buttons["NewDocumentButton"]
        XCTAssertTrue(newDocButton.waitForExistence(timeout: 5))
        newDocButton.tap()
        
        let programButton = app.buttons["ProgramButton"]
        XCTAssertTrue(programButton.waitForExistence(timeout: 5))
        programButton.tap()
        
        let programNode = app.staticTexts["New Program"]
        XCTAssertTrue(programNode.waitForExistence(timeout: 5))
    }
    
    func createFullTree() throws {
        try createProgramRoot()
        
        let addButton = app.windows["Untitled"].buttons["plus.square"]
        XCTAssertTrue(addButton.waitForExistence(timeout: 5))
        
        addButton.tap()
        let projectNode = app.staticTexts["New Project"]
        XCTAssertTrue(projectNode.waitForExistence(timeout: 5))
        
        addButton.tap()
        let aspectNode = app.staticTexts["New Aspect"]
        XCTAssertTrue(aspectNode.waitForExistence(timeout: 5))
        
        addButton.tap()
        let subjectNode = app.staticTexts["New Subject"]
        XCTAssertTrue(subjectNode.waitForExistence(timeout: 5))
        
        addButton.tap()
        let activityNode = app.staticTexts["New Activity"]
        XCTAssertTrue(activityNode.waitForExistence(timeout: 5))
        
        addButton.tap()
        let featureNode = app.staticTexts["New Feature"]
        XCTAssertTrue(featureNode.waitForExistence(timeout: 5))
    }
}
