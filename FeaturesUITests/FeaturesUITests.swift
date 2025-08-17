import XCTest

final class FeaturesUITests: BaseUITestCase {
    @MainActor
    func testLaunch() throws {
        let newDocButton = app.buttons["NewDocumentButton"]
        XCTAssertTrue(newDocButton.waitForExistence(timeout: 5))
        newDocButton.tap()
        
        let createRootNode = app.staticTexts["Create Root Node"]
        XCTAssertTrue(createRootNode.waitForExistence(timeout: 5))
    }
    
    @MainActor
    func testCreateProgramRootNode() throws {
        try createProgramRoot()
        let programNode = app.staticTexts["New Program"]
        XCTAssertTrue(programNode.waitForExistence(timeout: 10))
    }
    
    @MainActor
    func testAddProjectToProgram() throws {
        try createProgramRoot()
        XCUIApplication().windows["Untitled"].buttons["plus.square"].click()
        let projectNode = app.staticTexts["New Project"]
        XCTAssertTrue(projectNode.waitForExistence(timeout: 5))
    }
}
