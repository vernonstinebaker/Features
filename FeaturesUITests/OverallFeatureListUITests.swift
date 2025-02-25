import XCTest

final class OverallFeatureListUITests: XCTestCase {
    private var app: XCUIApplication! // Shared instance
    
    override func setUpWithError() throws {
        continueAfterFailure = false
        app = XCUIApplication()           // Initialize the shared instance
        app.launchArguments = ["-resetAppState"]
        app.launch()                      // Launch once per test
    }
    
    override func tearDownWithError() throws {
        app.terminate()                   // Ensure app closes after each test
        app = nil                         // Clean up reference
    }
    
    @MainActor
    func testAddFeatureToOverallFeatureList() throws {
        let newDocButton = app.buttons["New Document"]
        XCTAssertTrue(newDocButton.waitForExistence(timeout: 5))
        newDocButton.tap()
        
        let programButton = app.buttons["ProgramButton"]
        XCTAssertTrue(programButton.waitForExistence(timeout: 5))
        programButton.tap()
        
        let featureListTab = app.tabs["Overall Feature List"]
        XCTAssertTrue(featureListTab.waitForExistence(timeout: 5))
        featureListTab.tap() // Changed from click() to tap()
        
        // Use the correct accessibility identifier
        let newFeatureButton = app.buttons["New Feature"]
        XCTAssertTrue(newFeatureButton.waitForExistence(timeout: 5), "New Feature button should exist")
        newFeatureButton.tap() // Changed from click() to tap()
        
        // Look for the feature in the list context
        let featureList = app.descendants(matching: .any).matching(NSPredicate(format: "label CONTAINS 'New Feature'")).firstMatch
        XCTAssertTrue(featureList.waitForExistence(timeout: 5), "New Feature should appear in the list")
    }
    
    @MainActor
    func testAddAndEditFeatureInOverallFeatureList() throws {
        // First part: Add a new feature (same as your existing test)
        let newDocButton = app.buttons["New Document"]
        XCTAssertTrue(newDocButton.waitForExistence(timeout: 5))
        newDocButton.tap()
        
        let programButton = app.buttons["ProgramButton"]
        XCTAssertTrue(programButton.waitForExistence(timeout: 5))
        programButton.tap()
        
        let featureListTab = app.tabs["Overall Feature List"]
        XCTAssertTrue(featureListTab.waitForExistence(timeout: 5))
        featureListTab.click()
        
        let newFeatureButton = app.buttons["New Feature"]
        newFeatureButton.click()
        
        // Wait for the feature to appear
        sleep(1)
        
        // APPROACH: Understanding the SwiftUI List/TextField interaction pattern
        
        // Find the outline element
        let outline = app.outlines["FeatureListTab"]
        XCTAssertTrue(outline.exists, "Feature list outline should exist")
        
        // Get the first row
        let row = outline.children(matching: .outlineRow).firstMatch
        XCTAssertTrue(row.exists, "Feature row should exist")
        
        let cell = row.children(matching: .cell).firstMatch
        
        if cell.exists {
            let textBeginningCoordinate = cell.coordinate(withNormalizedOffset: CGVector(dx: 0.1, dy: 0.5))
            
            textBeginningCoordinate.tap()
            sleep(1)
        
            app.typeKey("a", modifierFlags: .command)
            sleep(1)
            app.typeKey(XCUIKeyboardKey.delete.rawValue, modifierFlags: [])
            sleep(1)
        
            app.typeText("Updated Feature Name")
            app.typeKey(XCUIKeyboardKey.return.rawValue, modifierFlags: [])
                
            let updatedText = app.staticTexts["Updated Feature Name"]
            XCTAssertTrue(updatedText.waitForExistence(timeout: 2), "Updated text should appear")
        }
    }
}
