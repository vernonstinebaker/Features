import XCTest

final class ParkingLotViewUITests: BaseUITestCase {
    @MainActor
    func testSingleFeatureAppearsInParkingLot() throws {
        try createFullTree()
        let parkingLotTab = app.tabs["Parking Lot Chart"]
        XCTAssertTrue(parkingLotTab.waitForExistence(timeout: 5))
        parkingLotTab.tap()
        
        let parkingLotScrollView = app.windows["Untitled"].scrollViews["ParkingLotTab"]
        let featureBoxes = parkingLotScrollView.textViews.matching(NSPredicate(format: "value == 'New Feature'"))
        XCTAssertEqual(featureBoxes.count, 1)
        XCTAssertTrue(featureBoxes.firstMatch.waitForExistence(timeout: 5))
    }
    
    @MainActor
    func testMultipleFeaturesAppearInParkingLot() throws {
        try createFullTree()
        
        let activityNode = app.staticTexts.matching(NSPredicate(format: "identifier BEGINSWITH 'TreeNodeTap-' AND value == 'New Activity'")).firstMatch
        XCTAssertTrue(activityNode.waitForExistence(timeout: 5))
        activityNode.tap()
        
        let addButton = app.windows["Untitled"].buttons["plus.square"]
        XCTAssertTrue(addButton.isEnabled)
        addButton.tap()
        
        activityNode.tap()
        
        let parkingLotTab = app.tabs["Parking Lot Chart"]
        XCTAssertTrue(parkingLotTab.waitForExistence(timeout: 5))
        parkingLotTab.tap()
        
        let parkingLotScrollView = app.windows["Untitled"].scrollViews["ParkingLotTab"]
        let featureBoxes = parkingLotScrollView.textViews.matching(NSPredicate(format: "value == 'New Feature'"))
        XCTAssertEqual(featureBoxes.count, 2)
        XCTAssertTrue(featureBoxes.element(boundBy: 0).waitForExistence(timeout: 5))
        XCTAssertTrue(featureBoxes.element(boundBy: 1).waitForExistence(timeout: 5))
    }
    
    @MainActor
    func testDragFeatureInParkingLot() throws {
        try createFullTree()
        
        let parkingLotTab = app.tabs["Parking Lot Chart"]
        XCTAssertTrue(parkingLotTab.waitForExistence(timeout: 5))
        parkingLotTab.tap()
        
        let parkingLotScrollView = app.windows["Untitled"].scrollViews["ParkingLotTab"]
        let initialFeatureBoxes = parkingLotScrollView.textViews.matching(NSPredicate(format: "value == 'New Feature'"))
        XCTAssertEqual(initialFeatureBoxes.count, 2)
        
        let featureBox1 = initialFeatureBoxes.element(boundBy: 0)
        XCTAssertTrue(featureBox1.waitForExistence(timeout: 5))
        featureBox1.tap()
        featureBox1.doubleTap()
        app.typeKey("a", modifierFlags: .command)
        Thread.sleep(forTimeInterval: 0.5)
        featureBox1.typeText("Feature A")
        
        let refreshedScrollView = app.windows["Untitled"].scrollViews["ParkingLotTab"]
        let featureBox2 = refreshedScrollView.textViews["New Feature"]
        XCTAssertTrue(featureBox2.waitForExistence(timeout: 5))
        featureBox2.tap()
        featureBox2.doubleTap()
        app.typeKey("a", modifierFlags: .command)
        Thread.sleep(forTimeInterval: 0.5)
        featureBox2.typeText("Feature B")
        Thread.sleep(forTimeInterval: 0.5)
        
        let updatedScrollView = app.windows["Untitled"].scrollViews["ParkingLotTab"]
        let updatedFeatureA = updatedScrollView.textViews["Feature A"]
        let updatedFeatureB = updatedScrollView.textViews["Feature B"]
        XCTAssertTrue(updatedFeatureA.waitForExistence(timeout: 10))
        XCTAssertTrue(updatedFeatureB.waitForExistence(timeout: 10))
        
        let dragStart = updatedFeatureA.coordinate(withNormalizedOffset: CGVector(dx: 0.5, dy: 1.0))
        let dragEnd = updatedFeatureB.coordinate(withNormalizedOffset: CGVector(dx: 0.5, dy: 1.0)).withOffset(CGVector(dx: 0, dy: 50))
        dragStart.press(forDuration: 0.5, thenDragTo: dragEnd)
        
        let finalScrollView = app.windows["Untitled"].scrollViews["ParkingLotTab"]
        let finalFeatureBoxes = finalScrollView.textViews
        XCTAssertTrue(finalFeatureBoxes.element(boundBy: 0).waitForExistence(timeout: 5))
        XCTAssertTrue(finalFeatureBoxes.element(boundBy: 1).waitForExistence(timeout: 5))
        XCTAssertEqual(finalFeatureBoxes.element(boundBy: 0).value as? String, "Feature B")
        XCTAssertEqual(finalFeatureBoxes.element(boundBy: 1).value as? String, "Feature A")
    }
}
