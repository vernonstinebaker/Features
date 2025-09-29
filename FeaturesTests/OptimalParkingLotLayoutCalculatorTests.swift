import XCTest
@testable import Features

final class OptimalParkingLotLayoutCalculatorTests: XCTestCase {
    
    func testEnhancedBinPackerInitialization() {
        let packer = EnhancedBinPacker(width: 400, height: 300, margin: 20)
        
        // Test that the packer exists
        XCTAssertNotNil(packer, "Bin packer should be initialized")
        
        // Test basic placement in an empty packer
        let rect = packer.findPlacement(width: 10, height: 10)
        XCTAssertNotNil(rect, "Should be able to place a small rectangle in empty packer")
        
        if let r = rect {
            print("Placed rect: \(r)")
            XCTAssertEqual(r.width, 10, accuracy: 0.1, "Rectangle width should be preserved")
            XCTAssertEqual(r.height, 10, accuracy: 0.1, "Rectangle height should be preserved")
            XCTAssertEqual(r.origin.x, 20, accuracy: 0.1, "Should start at margin X")
            XCTAssertEqual(r.origin.y, 20, accuracy: 0.1, "Should start at margin Y")
        }
    }
    
    func testEnhancedBinPackerCollisionDetection() {
        let packer = EnhancedBinPacker(width: 400, height: 300, margin: 20)
        
        // Place first rectangle - test smaller sizes first
        let rect1 = packer.findPlacement(width: 50, height: 40)
        XCTAssertNotNil(rect1, "First rectangle should be placed successfully")
        
        if let r1 = rect1 {
            print("First rect placed at: \(r1)")
            // Should be at margin position
            XCTAssertEqual(r1.origin.x, 20, accuracy: 0.1, "First rectangle X should be at margin position")
            XCTAssertEqual(r1.origin.y, 20, accuracy: 0.1, "First rectangle Y should be at margin position")
            XCTAssertEqual(r1.width, 50, accuracy: 0.1, "First rectangle width should be 50")
            XCTAssertEqual(r1.height, 40, accuracy: 0.1, "First rectangle height should be 40")
        } else {
            XCTFail("First rectangle placement failed")
            return
        }
        
        // Place second rectangle - should fit next to the first
        let rect2 = packer.findPlacement(width: 60, height: 50)
        XCTAssertNotNil(rect2, "Second rectangle should be placed successfully")
        
        if let r2 = rect2 {
            print("Second rect placed at: \(r2)")
        }
        
        // Verify no collision between rectangles
        if let r1 = rect1, let r2 = rect2 {
            let intersects = r1.intersects(r2)
            print("Rect1: \(r1), Rect2: \(r2), Intersects: \(intersects)")
            XCTAssertFalse(intersects, "Rectangles should not overlap - rect1: \(r1), rect2: \(r2)")
        }
    }
    
    func testOptimalLayoutCalculatorBasicFunctionality() {
        let canvasSize = CGSize(width: 600, height: 400)
        let calculator = OptimalParkingLotLayoutCalculator(
            canvasSize: canvasSize,
            spacing: 12,
            margin: 20,
            groupPadding: 12,
            headerHeight: 32
        )
        
        // Create test features
        let activity1 = Activity(name: "Test Activity 1")
        let activity2 = Activity(name: "Test Activity 2")
        
        let feature1 = Feature(name: "Feature 1")
        let feature2 = Feature(name: "Feature 2")
        let feature3 = Feature(name: "Feature 3")
        let feature4 = Feature(name: "Feature 4")
        
        activity1.addChild(feature1)
        activity1.addChild(feature2)
        activity2.addChild(feature3)
        activity2.addChild(feature4)
        
        let _ = [feature1, feature2, feature3, feature4]
        
        let groupInputs = [
            ParkingLotFitGroupInput(title: "Activity 1 Group", features: [feature1, feature2]),
            ParkingLotFitGroupInput(title: "Activity 2 Group", features: [feature3, feature4])
        ]
        
        let result = calculator.calculateOptimalLayout(for: groupInputs)
        
        XCTAssertNotNil(result, "Layout calculation should succeed")
        XCTAssertEqual(result?.groups.count, 2, "Should have 2 groups")
    }
    
    func testGroupSizeCalculationConsistency() {
        let canvasSize = CGSize(width: 600, height: 400)
        let calculator = OptimalParkingLotLayoutCalculator(
            canvasSize: canvasSize,
            spacing: 12,
            margin: 20,
            groupPadding: 12,
            headerHeight: 32
        )
        
        let activity = Activity(name: "Test Activity")
        
        let features = (1...6).map { 
            let feature = Feature(name: "Feature \($0)")
            activity.addChild(feature)
            return feature
        }
        
        let groupInputs = [
            ParkingLotFitGroupInput(title: "Test Group", features: features)
        ]
        
        let result = calculator.calculateOptimalLayout(for: groupInputs)
        
        XCTAssertNotNil(result, "Layout calculation should succeed")
        XCTAssertGreaterThanOrEqual(result?.groups.count ?? 0, 1, "Should have at least 1 group")
        XCTAssertLessThanOrEqual(result?.groups.count ?? 0, 2, "Should have at most 2 groups")
        if let group = result?.groups.first,
           let arrangement = group.arrangement,
           let position = group.position {
            
            // Verify rendered size matches calculated size
            XCTAssertEqual(position.width, arrangement.totalSize.width, accuracy: 0.1, 
                          "Rendered width should match calculated total size width")
            XCTAssertEqual(position.height, arrangement.totalSize.height, accuracy: 0.1, 
                          "Rendered height should match calculated total size height")
        }
    }
}