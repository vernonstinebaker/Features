import XCTest

final class OverallFeatureListUITests: BaseUITestCase {
    @MainActor
    func testAddFeatureToOverallFeatureList() throws {
        try createProgramRoot()
        
        let featureListTab = app.tabs["Overall Feature List"]
        XCTAssertTrue(featureListTab.waitForExistence(timeout: 5))
        featureListTab.tap()
        
        let newFeatureButton = app.buttons["New Feature"]
        XCTAssertTrue(newFeatureButton.waitForExistence(timeout: 5))
        newFeatureButton.tap()
        
        let featureList = app.descendants(matching: .any).matching(NSPredicate(format: "label CONTAINS 'New Feature'")).firstMatch
        XCTAssertTrue(featureList.waitForExistence(timeout: 5))
    }
    
    @MainActor
    func testAddAndEditFeatureInOverallFeatureList() throws {
        try createProgramRoot()
        
        let featureListTab = app.tabs["Overall Feature List"]
        XCTAssertTrue(featureListTab.waitForExistence(timeout: 5))
        featureListTab.click()
        
        let newFeatureButton = app.buttons["New Feature"]
        newFeatureButton.click()
        
        sleep(1)
        
        let outline = app.outlines["FeatureListTab"]
        XCTAssertTrue(outline.exists)
        
        let row = outline.children(matching: .outlineRow).firstMatch
        XCTAssertTrue(row.exists)
        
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
            XCTAssertTrue(nameField.waitForExistence(timeout: 5))
            XCTAssertEqual(nameField.value as? String, "Updated Feature Name")
        }
    }
    
    @MainActor
    func testDeleteFeatureFromOverallFeatureList() throws {
        try createProgramRoot()
        
        let featureListTab = app.tabs["Overall Feature List"]
        XCTAssertTrue(featureListTab.waitForExistence(timeout: 5))
        featureListTab.tap()
        
        let newFeatureButton = app.buttons["New Feature"]
        XCTAssertTrue(newFeatureButton.waitForExistence(timeout: 5))
        newFeatureButton.tap()
        sleep(1)
        
        newFeatureButton.tap()
        sleep(1)
        
        let outline = app.outlines["FeatureListTab"]
        XCTAssertTrue(outline.exists)
        
        let firstRow = outline.children(matching: .outlineRow).element(boundBy: 0)
        XCTAssertTrue(firstRow.waitForExistence(timeout: 5))
        
        firstRow.swipeLeft()
        
        let deleteButton = firstRow.buttons["Delete"]
        XCTAssertTrue(deleteButton.waitForExistence(timeout: 5))
        deleteButton.tap()
        
        let remainingRows = outline.children(matching: .outlineRow)
        XCTAssertEqual(remainingRows.count, 1)
        
        let deletedFeatureText = app.staticTexts["New Feature"]
        XCTAssertFalse(deletedFeatureText.waitForExistence(timeout: 2))
    }
    
    @MainActor
    func testReorderFeatureInOverallFeatureList() throws {
        try createProgramRoot()
        
        let featureListTab = app.tabs["Overall Feature List"]
        XCTAssertTrue(featureListTab.waitForExistence(timeout: 5))
        featureListTab.tap()
        
        let newFeatureButton = app.buttons["New Feature"]
        XCTAssertTrue(newFeatureButton.waitForExistence(timeout: 5))
        newFeatureButton.tap()
        sleep(1)
        
        var outline = app.outlines["FeatureListTab"]
        let firstRow = outline.children(matching: .outlineRow).element(boundBy: 0)
        let firstCell = firstRow.children(matching: .cell).firstMatch
        XCTAssertTrue(firstCell.waitForExistence(timeout: 5))
        let firstTextCoordinate = firstCell.coordinate(withNormalizedOffset: CGVector(dx: 0.1, dy: 0.5))
        firstTextCoordinate.tap()
        sleep(1)
        app.typeKey("a", modifierFlags: .command)
        sleep(1)
        app.typeKey(XCUIKeyboardKey.delete.rawValue, modifierFlags: [])
        sleep(1)
        app.typeText("Feature A")
        app.typeKey(XCUIKeyboardKey.return.rawValue, modifierFlags: [])
        sleep(1)
        
        newFeatureButton.tap()
        sleep(1)
        outline = app.outlines["FeatureListTab"]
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
        
        let dragHandle = firstCell.images["line.3.horizontal"]
        XCTAssertTrue(dragHandle.waitForExistence(timeout: 5))
        
        let startPoint = dragHandle.coordinate(withNormalizedOffset: CGVector(dx: 0.5, dy: 0.5))
        let endPoint = secondCell.coordinate(withNormalizedOffset: CGVector(dx: 0.5, dy: 1.5))
        startPoint.press(forDuration: 0.5, thenDragTo: endPoint)
        sleep(1)
        
        outline = app.outlines["FeatureListTab"]
        let updatedFirstRow = outline.children(matching: .outlineRow).element(boundBy: 0)
        let updatedSecondRow = outline.children(matching: .outlineRow).element(boundBy: 1)
        
        let updatedFirstCellText = updatedFirstRow.textFields.matching(NSPredicate(format: "identifier BEGINSWITH 'featureNameField-'")).firstMatch
        let updatedSecondCellText = updatedSecondRow.textFields.matching(NSPredicate(format: "identifier BEGINSWITH 'featureNameField-'")).firstMatch
        
        XCTAssertTrue(updatedFirstCellText.waitForExistence(timeout: 5))
        XCTAssertTrue(updatedSecondCellText.waitForExistence(timeout: 5))
        
        XCTAssertEqual(updatedFirstCellText.value as? String, "Feature B")
        XCTAssertEqual(updatedSecondCellText.value as? String, "Feature A")
    }
    
    @MainActor
    func testAssignFeatureToAspectFromOverallFeatureList() throws {
        try createFullTree()
        
        let featureListTab = app.tabs["Overall Feature List"]
        XCTAssertTrue(featureListTab.waitForExistence(timeout: 5))
        featureListTab.tap()
        
        let newFeatureButton = app.buttons["New Feature"]
        XCTAssertTrue(newFeatureButton.waitForExistence(timeout: 5))
        newFeatureButton.tap()
        sleep(1)
        
        let outline = app.outlines["FeatureListTab"]
        XCTAssertTrue(outline.exists)
        
        let firstRow = outline.children(matching: .outlineRow).element(boundBy: 0)
        XCTAssertTrue(firstRow.waitForExistence(timeout: 5))
        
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
        
        let rowCoordinate = firstRow.coordinate(withNormalizedOffset: CGVector(dx: 0.1, dy: 0.5))
        rowCoordinate.rightClick()
        let assignOption = app.menuItems["New Program → New Project → New Aspect → New Subject → New Activity"]
        XCTAssertTrue(assignOption.waitForExistence(timeout: 2))
        assignOption.click()
        sleep(1)
        
        let remainingRows = outline.children(matching: .outlineRow)
        XCTAssertEqual(remainingRows.count, 0)
        
        let activityNode = app.staticTexts["New Activity"]
        XCTAssertTrue(activityNode.exists)
        
        let featureNode = app.staticTexts["Unique Feature"]
        if !featureNode.exists {
            let anyFeatureElement = app.descendants(matching: .any)
                .matching(NSPredicate(format: "label CONTAINS 'Unique Feature' OR value CONTAINS 'Unique Feature'"))
                .firstMatch
            XCTAssertTrue(anyFeatureElement.exists)
        } else {
            XCTAssertTrue(featureNode.exists)
        }
    }
}
