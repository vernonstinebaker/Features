import XCTest
@testable import Features

final class FeatureTests: XCTestCase {

    var feature: Feature!
    var milestoneDefinition: MilestoneDefinition!
    var milestoneDefinition2: MilestoneDefinition!
    var milestoneDefinition3: MilestoneDefinition!
    var aspect: Aspect!
    var program: Program!
    var project: Project!
    var subject: Subject!
    var activity: Activity!
    var undoManager: UndoManager!

    override func setUp() {
        super.setUp()
        feature = Feature(name: "Test Feature")
        milestoneDefinition = MilestoneDefinition(name: "Test Milestone", effort: 25)
        milestoneDefinition2 = MilestoneDefinition(name: "Test Milestone 2", effort: 35)
        milestoneDefinition3 = MilestoneDefinition(name: "Test Milestone 3", effort: 40)
        aspect = Aspect(name: "Test Aspect")
        aspect.info = AspectInfo()
        aspect.info?.milestoneDefinitions = [milestoneDefinition, milestoneDefinition2, milestoneDefinition3]

        activity = Activity(name: "Activity")
        subject = Subject(name: "Subject")
        project = Project(name: "Project")
        program = Program(name: "Program")

        activity.addChild(feature)
        subject.addChild(activity)
        aspect.addChild(subject)
        project.addChild(aspect)
        program.addChild(project)
        undoManager = UndoManager()
    }

    override func tearDown() {
        feature = nil
        milestoneDefinition = nil
        milestoneDefinition2 = nil
        milestoneDefinition3 = nil
        aspect = nil
        activity = nil
        subject = nil
        project = nil
        program = nil
        undoManager = nil
        super.tearDown()
    }

    // MARK: - Milestone Management Tests

    func testUpdateMilestones() {
        let expectation = XCTestExpectation(description: "Milestones updated")
        
        feature.updateMilestones()
        
        DispatchQueue.main.async {
            XCTAssertEqual(self.feature.milestones?.count, 3)
            XCTAssertEqual(self.feature.milestones?.first?.definition?.name, "Test Milestone")
            expectation.fulfill()
        }
        wait(for: [expectation], timeout: 1.0)
    }

    func testMarkMilestoneComplete() {
        let expectation = XCTestExpectation(description: "Milestone marked complete")
       
        let milestone = Milestone(definition: milestoneDefinition)
        feature.milestones = [milestone]
        
         if let index = feature.milestones?.firstIndex(where: { $0.id == milestone.id }) {
            feature.milestones?[index].status = .complete
        }
         
        DispatchQueue.main.async {
             XCTAssertEqual(self.feature.milestones?.first?.status, .complete)
            expectation.fulfill()
         }
         wait(for: [expectation], timeout: 1.0)
    }
    
    func testMarkMilestoneNotComplete() {
        let expectation = XCTestExpectation(description: "Milestone marked not complete")
        let milestone = Milestone(definition: milestoneDefinition, status: .complete)
        feature.milestones = [milestone]
        
        if let index = feature.milestones?.firstIndex(where: { $0.id == milestone.id }) {
            feature.milestones?[index].status = .notStarted
       }
        
        DispatchQueue.main.async {
            XCTAssertEqual(self.feature.milestones?.first?.status, .notStarted)
           expectation.fulfill()
        }
         wait(for: [expectation], timeout: 1.0)
     }
    
    func testUpdateMilestones_MultipleMilestones() {
           let expectation = XCTestExpectation(description: "Multiple milestones are updated")
        feature.updateMilestones()
    
           DispatchQueue.main.async {
             XCTAssertEqual(self.feature.milestones?.count, 3)
             XCTAssertEqual(self.feature.milestones?[0].definition?.name, "Test Milestone")
             XCTAssertEqual(self.feature.milestones?[1].definition?.name, "Test Milestone 2")
             XCTAssertEqual(self.feature.milestones?[2].definition?.name, "Test Milestone 3")
              expectation.fulfill()
         }
        wait(for: [expectation], timeout: 1.0)
    }
    
    func testUpdateMilestones_NoAspect() {
         let feature2 = Feature(name: "Test Feature 2")
           let expectation = XCTestExpectation(description: "No aspect test complete")
        
           feature2.updateMilestones()
        
          DispatchQueue.main.async {
             XCTAssertNil(feature2.milestones)
             expectation.fulfill()
           }
          wait(for: [expectation], timeout: 1.0)
    }

     func testMarkMilestoneComplete_InvalidIndex() {
        let milestone = Milestone(definition: milestoneDefinition)
        feature.milestones = [milestone]
         let expectation = XCTestExpectation(description: "Invalid index test complete")
        
           // Attempting to set status on an out of bounds index does nothing.
         if feature.milestones?.indices.contains(1) == true {
             feature.milestones?[1].status = .complete
         }
         
        
         DispatchQueue.main.async {
             XCTAssertEqual(self.feature.milestones?.first?.status, .notStarted)
             expectation.fulfill()
         }
        wait(for: [expectation], timeout: 1.0)
     }
    
    // MARK: - Progress Calculation Tests

    func testCalculateProgress() {
        let milestone = Milestone(definition: milestoneDefinition, status: .complete)
        feature.milestones = [milestone]
        feature.updateMilestones()
      
        feature.calculateProgress()
         if let progress = feature.progress {
              XCTAssertEqual(progress.completed, 25)
         } else {
             XCTFail("Progress should not be nil")
         }
    }
    
     func testCalculateProgress_MultipleMilestones() {
           // Test: progress is calculated correctly with multiple milestones
          let milestone1 = Milestone(definition: milestoneDefinition, status: .complete)
         let milestone2 = Milestone(definition: milestoneDefinition2, status: .complete)
         let milestone3 = Milestone(definition: milestoneDefinition3, status: .notStarted)
        
          feature.milestones = [milestone1, milestone2, milestone3]
         feature.updateMilestones()
        feature.calculateProgress()
       
         if let progress = feature.progress {
            XCTAssertEqual(progress.completed, 60)
           } else {
               XCTFail("Progress should not be nil")
           }
      }
    
    // MARK: - Property Tests
    
    func testStatus() {
        feature.status = .complete
        XCTAssertEqual(feature.status, .complete)
    }
    
    func testDisplayOrder() {
        feature.displayOrder = 1
        XCTAssertEqual(feature.displayOrder, 1)
    }
    
    func testInitials() {
        feature.initials = "VS"
        XCTAssertEqual(feature.initials, "VS")
    }
    
    func testWorkPackageId() {
          let id = UUID()
        feature.workPackageId = id
          XCTAssertEqual(feature.workPackageId, id)
    }
}
