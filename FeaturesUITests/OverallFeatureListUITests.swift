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
        let newDocButton = app.buttons["NewDocumentButton"]
        XCTAssertTrue(newDocButton.waitForExistence(timeout: 5), "New Document button should appear")
        newDocButton.tap()
        
        let createRootNode = app.staticTexts["Create Root Node"]
        XCTAssertTrue(createRootNode.waitForExistence(timeout: 5), "Root node creation screen should appear")
        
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
        let newDocButton = app.buttons["NewDocumentButton"]
        XCTAssertTrue(newDocButton.waitForExistence(timeout: 5), "New Document button should appear")
        newDocButton.tap()
        
        let createRootNode = app.staticTexts["Create Root Node"]
        XCTAssertTrue(createRootNode.waitForExistence(timeout: 5), "Root node creation screen should appear")
        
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
            
            
            let nameField = cell.textFields.matching(NSPredicate(format: "identifier BEGINSWITH 'featureNameField-'")).firstMatch
            XCTAssertTrue(nameField.waitForExistence(timeout: 5), "Feature name text field should exist")
            XCTAssertEqual(nameField.value as? String, "Updated Feature Name", "Text field should contain 'Updated Feature Name'")
        }
    }
    
    @MainActor
    func testDeleteFeatureFromOverallFeatureList() throws {
        // Navigate to Overall Feature List
        let newDocButton = app.buttons["NewDocumentButton"]
        XCTAssertTrue(newDocButton.waitForExistence(timeout: 5), "New Document button should appear")
        newDocButton.tap()
        
        let createRootNode = app.staticTexts["Create Root Node"]
        XCTAssertTrue(createRootNode.waitForExistence(timeout: 5), "Root node creation screen should appear")
        
        let programButton = app.buttons["ProgramButton"]
        XCTAssertTrue(programButton.waitForExistence(timeout: 5))
        programButton.tap()
        
        let featureListTab = app.tabs["Overall Feature List"]
        XCTAssertTrue(featureListTab.waitForExistence(timeout: 5))
        featureListTab.tap()
        
        // Add two features
        let newFeatureButton = app.buttons["New Feature"]
        XCTAssertTrue(newFeatureButton.waitForExistence(timeout: 5))
        newFeatureButton.tap()
        sleep(1) // Wait for first feature to settle
        
        newFeatureButton.tap()
        sleep(1) // Wait for second feature to settle
        
        // Find the outline and first row
        let outline = app.outlines["FeatureListTab"]
        XCTAssertTrue(outline.exists, "Feature list outline should exist")
        
        let firstRow = outline.children(matching: .outlineRow).element(boundBy: 0)
        XCTAssertTrue(firstRow.waitForExistence(timeout: 5), "First feature row should exist")
        
        // Swipe left to reveal delete action
        firstRow.swipeLeft()
        
        // Tap the trash can (delete button)
        let deleteButton = firstRow.buttons["Delete"]
        XCTAssertTrue(deleteButton.waitForExistence(timeout: 5), "Delete button should appear after swipe")
        deleteButton.tap()
        
        // Verify the feature is gone (check remaining row count or absence of "New Feature")
        let remainingRows = outline.children(matching: .outlineRow)
        XCTAssertEqual(remainingRows.count, 1, "Only one feature should remain after deletion")
        
        let deletedFeatureText = app.staticTexts["New Feature"]
        XCTAssertFalse(deletedFeatureText.waitForExistence(timeout: 2), "Deleted feature should no longer exist")
    }
    
    @MainActor
    func testReorderFeatureInOverallFeatureList() throws {
        // Navigate to Overall Feature List
        let newDocButton = app.buttons["NewDocumentButton"]
        XCTAssertTrue(newDocButton.waitForExistence(timeout: 5), "New Document button should appear")
        newDocButton.tap()
        
        let createRootNode = app.staticTexts["Create Root Node"]
        XCTAssertTrue(createRootNode.waitForExistence(timeout: 5), "Root node creation screen should appear")
        
        let programButton = app.buttons["ProgramButton"]
        XCTAssertTrue(programButton.waitForExistence(timeout: 5))
        programButton.tap()
        
        let featureListTab = app.tabs["Overall Feature List"]
        XCTAssertTrue(featureListTab.waitForExistence(timeout: 5))
        featureListTab.tap()
        
        // Add two features
        let newFeatureButton = app.buttons["New Feature"]
        XCTAssertTrue(newFeatureButton.waitForExistence(timeout: 5))
        newFeatureButton.tap()
        sleep(1) // Wait for first feature
        
        // Edit the first feature’s name to "Feature A"
        var outline = app.outlines["FeatureListTab"]
        let firstRow = outline.children(matching: .outlineRow).element(boundBy: 0)
        let firstCell = firstRow.children(matching: .cell).firstMatch
        XCTAssertTrue(firstCell.waitForExistence(timeout: 5))
        let firstTextCoordinate = firstCell.coordinate(withNormalizedOffset: CGVector(dx: 0.1, dy: 0.5))
        firstTextCoordinate.tap()
        sleep(1)
        app.typeKey("a", modifierFlags: .command) // Select all
        sleep(1)
        app.typeKey(XCUIKeyboardKey.delete.rawValue, modifierFlags: [])
        sleep(1)
        app.typeText("Feature A")
        app.typeKey(XCUIKeyboardKey.return.rawValue, modifierFlags: [])
        sleep(1)
        
        // Add and name the second feature "Feature B"
        newFeatureButton.tap()
        sleep(1)
        outline = app.outlines["FeatureListTab"] // Refresh outline
        let secondRow = outline.children(matching: .outlineRow).element(boundBy: 1)
        let secondCell = secondRow.children(matching: .cell).firstMatch
        XCTAssertTrue(secondCell.waitForExistence(timeout: 5))
        let secondTextCoordinate = secondCell.coordinate(withNormalizedOffset: CGVector(dx: 0.1, dy: 0.5))
        secondTextCoordinate.tap()
        sleep(1)
        app.typeKey("a", modifierFlags: .command)
        sleep(1)
        app.typeKey(XCUIKeyboardKey.delete.rawValue, modifierFlags: [])
        sleep(1)
        app.typeText("Feature B")
        app.typeKey(XCUIKeyboardKey.return.rawValue, modifierFlags: [])
        sleep(1)
        
        // Drag Feature A (first row) below Feature B (second row)
        let dragHandle = firstCell.images["line.3.horizontal"]
        XCTAssertTrue(dragHandle.waitForExistence(timeout: 5), "Drag handle should exist")
        
        let startPoint = dragHandle.coordinate(withNormalizedOffset: CGVector(dx: 0.5, dy: 0.5))
        let endPoint = secondCell.coordinate(withNormalizedOffset: CGVector(dx: 0.5, dy: 1.5)) // Below second row
        startPoint.press(forDuration: 0.5, thenDragTo: endPoint)
        sleep(1)
        
        // Verify the new order: Feature B at index 0, Feature A at index 1
        outline = app.outlines["FeatureListTab"] // Refresh after reorder
        let updatedFirstRow = outline.children(matching: .outlineRow).element(boundBy: 0)
        let updatedSecondRow = outline.children(matching: .outlineRow).element(boundBy: 1)
        
        let updatedFirstCellText = updatedFirstRow.textFields.matching(NSPredicate(format: "identifier BEGINSWITH 'featureNameField-'")).firstMatch
        let updatedSecondCellText = updatedSecondRow.textFields.matching(NSPredicate(format: "identifier BEGINSWITH 'featureNameField-'")).firstMatch
        
        XCTAssertTrue(updatedFirstCellText.waitForExistence(timeout: 5))
        XCTAssertTrue(updatedSecondCellText.waitForExistence(timeout: 5))
        
        XCTAssertEqual(updatedFirstCellText.value as? String, "Feature B", "Feature B should now be first")
        XCTAssertEqual(updatedSecondCellText.value as? String, "Feature A", "Feature A should now be second")
    }
    
    @MainActor
    func testAssignFeatureToAspectFromOverallFeatureList() throws {
        // Navigate and create Program
        let newDocButton = app.buttons["NewDocumentButton"]
        XCTAssertTrue(newDocButton.waitForExistence(timeout: 5), "New Document button should appear")
        newDocButton.tap()
        
        let createRootNode = app.staticTexts["Create Root Node"]
        XCTAssertTrue(createRootNode.waitForExistence(timeout: 5), "Root node creation screen should appear")
        
        let programButton = app.buttons["ProgramButton"]
        XCTAssertTrue(programButton.waitForExistence(timeout: 5))
        programButton.tap()
        
        let programNode = app.staticTexts["New Program"]
        XCTAssertTrue(programNode.waitForExistence(timeout: 5), "Program node should appear")
        
        // Add hierarchy via toolbar (Program → Project → Aspect → Subject → Activity)
        let addButton = app.windows["Untitled"].buttons["plus.square"]
        XCTAssertTrue(addButton.waitForExistence(timeout: 5))
        
        addButton.click() // Adds Project
        sleep(1)
        let projectNode = app.staticTexts["New Project"]
        XCTAssertTrue(projectNode.waitForExistence(timeout: 5), "Project node should appear")
        
        addButton.click() // Adds Aspect
        sleep(1)
        let aspectNode = app.staticTexts["New Aspect"]
        XCTAssertTrue(aspectNode.waitForExistence(timeout: 5), "Aspect node should appear")
        
        addButton.click() // Adds Subject
        sleep(1)
        let subjectNode = app.staticTexts["New Subject"]
        XCTAssertTrue(subjectNode.waitForExistence(timeout: 5), "Subject node should appear")
        
        addButton.click() // Adds Activity
        sleep(1)
        let activityNode = app.staticTexts["New Activity"]
        XCTAssertTrue(activityNode.waitForExistence(timeout: 5), "Activity node should appear")
        
        // Switch to Overall Feature List
        let featureListTab = app.tabs["Overall Feature List"]
        XCTAssertTrue(featureListTab.waitForExistence(timeout: 5))
        featureListTab.tap()
        
        // Add a feature and rename it to "Unique Feature"
        let newFeatureButton = app.buttons["New Feature"]
        XCTAssertTrue(newFeatureButton.waitForExistence(timeout: 5))
        newFeatureButton.tap()
        sleep(1)
        
        let outline = app.outlines["FeatureListTab"]
        XCTAssertTrue(outline.exists, "Feature list outline should exist")
        
        let firstRow = outline.children(matching: .outlineRow).element(boundBy: 0)
        XCTAssertTrue(firstRow.waitForExistence(timeout: 5), "Feature row should exist")
        
        let firstCell = firstRow.children(matching: .cell).firstMatch
        XCTAssertTrue(firstCell.waitForExistence(timeout: 5))
        let textCoordinate = firstCell.coordinate(withNormalizedOffset: CGVector(dx: 0.1, dy: 0.5))
        textCoordinate.tap()
        sleep(1)
        app.typeKey("a", modifierFlags: .command)
        sleep(1)
        app.typeKey(XCUIKeyboardKey.delete.rawValue, modifierFlags: [])
        sleep(1)
        app.typeText("Unique Feature")
        app.typeKey(XCUIKeyboardKey.return.rawValue, modifierFlags: [])
        sleep(1)
        
        // Open context menu and assign to activity
        let rowCoordinate = firstRow.coordinate(withNormalizedOffset: CGVector(dx: 0.1, dy: 0.5))
        rowCoordinate.rightClick()
        let assignOption = app.menuItems["New Program → New Project → New Aspect → New Subject → New Activity"]
        XCTAssertTrue(assignOption.waitForExistence(timeout: 2), "Assign to activity menu item should exist")
        assignOption.click()
        sleep(1)
        
        // Verify the feature is removed from Overall Feature List (row count = 0)
        let remainingRows = outline.children(matching: .outlineRow)
        XCTAssertEqual(remainingRows.count, 0, "Overall Feature List should be empty after assignment")
        sleep(1)
        
        // Print all static texts to help debug
        print("All static texts after assignment:")
        let allTexts = app.staticTexts.allElementsBoundByIndex
        for (index, text) in allTexts.enumerated() {
            print("[\(index)] \(text.label) - Exists: \(text.exists)")
        }
        
        // Look for the feature in the tree
        // We'll use the existing activityNode variable
        XCTAssertTrue(activityNode.exists, "Activity node should still exist")
        
        // Look for the feature node
        let featureNode = app.staticTexts["Unique Feature"]
        
        // If we can't find it directly, try a more flexible approach
        if !featureNode.exists {
            // Print all static texts to help debug
            print("All static texts after assignment:")
            let allTexts = app.staticTexts.allElementsBoundByIndex
            for (index, text) in allTexts.enumerated() {
                print("[\(index)] \(text.label) - Exists: \(text.exists)")
            }
            
            // Try to find any element containing "Unique Feature"
            let anyFeatureElement = app.descendants(matching: .any)
                .matching(NSPredicate(format: "label CONTAINS 'Unique Feature' OR value CONTAINS 'Unique Feature'"))
                .firstMatch
            
            XCTAssertTrue(anyFeatureElement.exists, "Unique Feature should appear somewhere in the UI")
        } else {
            XCTAssertTrue(featureNode.exists, "Unique Feature should appear in the tree")
        }
    }
}
