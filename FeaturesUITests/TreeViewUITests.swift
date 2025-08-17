import XCTest

final class TreeViewUITests: BaseUITestCase {
    @MainActor
    func testExpandCollapseNode() throws {
        try createProgramRoot()
        
        let programNode = app.staticTexts.matching(NSPredicate(format: "identifier == 'RootNodeTap' AND value == 'New Program'")).firstMatch
        XCTAssertTrue(programNode.waitForExistence(timeout: 5))
        
        let chevron = app.images["RootNodeTap"]
        XCTAssertTrue(chevron.waitForExistence(timeout: 5))
        
        let addButton = app.windows["Untitled"].buttons["plus.square"]
        XCTAssertTrue(addButton.waitForExistence(timeout: 5))
        addButton.tap()
        
        chevron.tap()
        Thread.sleep(forTimeInterval: 0.5)
        
        let projectNode = app.staticTexts.matching(NSPredicate(format: "identifier BEGINSWITH 'TreeNodeTap-' AND value == 'New Project'")).firstMatch
        XCTAssertFalse(projectNode.waitForExistence(timeout: 2))
        
        chevron.tap()
        Thread.sleep(forTimeInterval: 1.0)
        
        XCTAssertTrue(projectNode.waitForExistence(timeout: 5))
    }
    
    @MainActor
    func testDeleteNode() throws {
        try createProgramRoot()
        
        let addButton = app.windows["Untitled"].buttons["plus.square"]
        XCTAssertTrue(addButton.waitForExistence(timeout: 5))
        addButton.tap()
        
        let projectNode = app.staticTexts["New Project"]
        XCTAssertTrue(projectNode.waitForExistence(timeout: 5))
        
        let deleteButton = app.windows["Untitled"].buttons["minus.square"]
        XCTAssertTrue(deleteButton.waitForExistence(timeout: 5))
        deleteButton.tap()
        
        XCTAssertFalse(projectNode.waitForExistence(timeout: 2))
    }
    
    @MainActor
    func testAddChildViaContextMenu() throws {
        try createProgramRoot()
        
        Thread.sleep(forTimeInterval: 1.0)
        
        let programNode = app.staticTexts.matching(NSPredicate(format: "identifier == 'RootNodeTap' AND value == 'New Program'")).firstMatch
        XCTAssertTrue(programNode.waitForExistence(timeout: 5))
        
        programNode.rightClick()
        Thread.sleep(forTimeInterval: 0.5)
        
        let contextMenu = app.windows["Untitled"].menus.firstMatch
        let addProjectButton = contextMenu.menuItems["Add Project"]
        XCTAssertTrue(addProjectButton.waitForExistence(timeout: 5))
        addProjectButton.tap()
        
        let projectNode = app.staticTexts.matching(NSPredicate(format: "identifier BEGINSWITH 'TreeNodeTap-' AND value == 'New Project'")).firstMatch
        XCTAssertTrue(projectNode.waitForExistence(timeout: 5))
    }
    
    @MainActor
    func testDeleteNodeViaContextMenu() throws {
        try createProgramRoot()
        
        let addButton = app.windows["Untitled"].buttons["plus.square"]
        XCTAssertTrue(addButton.waitForExistence(timeout: 5))
        addButton.tap()
        
        Thread.sleep(forTimeInterval: 1.0)
        
        let projectNode = app.staticTexts.matching(NSPredicate(format: "identifier BEGINSWITH 'TreeNodeTap-' AND value == 'New Project'")).firstMatch
        XCTAssertTrue(projectNode.waitForExistence(timeout: 5))
        
        projectNode.rightClick()
        Thread.sleep(forTimeInterval: 0.5)
        
        let contextMenu = app.windows["Untitled"].menus.firstMatch
        let deleteButton = contextMenu.menuItems["Delete"]
        XCTAssertTrue(deleteButton.waitForExistence(timeout: 5))
        deleteButton.tap()
        
        XCTAssertFalse(projectNode.waitForExistence(timeout: 2))
    }
    
    @MainActor
    func testNodeSelection() throws {
        try createProgramRoot()
        
        Thread.sleep(forTimeInterval: 1.0)
        
        let programNode = app.staticTexts.matching(NSPredicate(format: "identifier == 'RootNodeTap' AND value == 'New Program'")).firstMatch
        XCTAssertTrue(programNode.waitForExistence(timeout: 5))
        
        programNode.tap()
        Thread.sleep(forTimeInterval: 0.5)
        
        let detailName = app.windows["Untitled"].staticTexts["New Program"]
        XCTAssertTrue(detailName.waitForExistence(timeout: 5))
    }
    
    @MainActor
    func testMultiLevelHierarchy() throws {
        try createProgramRoot()
        
        let programNode = app.staticTexts.matching(NSPredicate(format: "identifier == 'RootNodeTap' AND value == 'New Program'")).firstMatch
        XCTAssertTrue(programNode.waitForExistence(timeout: 5))
        
        programNode.rightClick()
        Thread.sleep(forTimeInterval: 0.5)
        app.windows["Untitled"].menus.firstMatch.menuItems["Add Project"].tap()
        
        let projectNode = app.staticTexts.matching(NSPredicate(format: "identifier BEGINSWITH 'TreeNodeTap-' AND value == 'New Project'")).firstMatch
        XCTAssertTrue(projectNode.waitForExistence(timeout: 5))
        
        projectNode.rightClick()
        Thread.sleep(forTimeInterval: 0.5)
        app.windows["Untitled"].menus.firstMatch.menuItems["Add Aspect"].tap()
        
        let aspectNode = app.staticTexts.matching(NSPredicate(format: "identifier BEGINSWITH 'TreeNodeTap-' AND value == 'New Aspect'")).firstMatch
        XCTAssertTrue(aspectNode.waitForExistence(timeout: 5))
    }
    
    @MainActor
    func testProgressDisplay() throws {
        try createProgramRoot()
        
        Thread.sleep(forTimeInterval: 1.0)
        
        let programNode = app.staticTexts.matching(NSPredicate(format: "identifier == 'RootNodeTap' AND value == 'New Program'")).firstMatch
        XCTAssertTrue(programNode.waitForExistence(timeout: 5))
        
        let progressText = app.staticTexts.matching(NSPredicate(format: "identifier == 'RootNodeTap' AND value == '0%'")).firstMatch
        XCTAssertTrue(progressText.waitForExistence(timeout: 5))
    }
    
    @MainActor
    func testFullTreeHierarchy() throws {
        try createFullTree()
    }
}
