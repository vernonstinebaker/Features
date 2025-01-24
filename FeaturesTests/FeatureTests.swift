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
        feature.markMilestoneComplete(at: 0, isComplete: true)
        feature.invalidateProgress()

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
        feature.markMilestoneComplete(at: 0, isComplete: false)
        feature.invalidateProgress()
        
        DispatchQueue.main.async {
           XCTAssertEqual(self.feature.milestones?.first?.status, .notstarted)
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
         feature.markMilestoneComplete(at: 1, isComplete: true)
         feature.invalidateProgress()
        
         DispatchQueue.main.async {
            XCTAssertEqual(self.feature.milestones?.first?.status, .notstarted)
             expectation.fulfill()
         }
        wait(for: [expectation], timeout: 1.0)
     }
    
    // MARK: - Progress Calculation Tests

    func testCalculateProgress() {
        let milestone = Milestone(definition: milestoneDefinition, status: .complete)
        feature.milestones = [milestone]
        feature.updateMilestones()
        feature.invalidateProgress()
        
        let progress = feature.calculateProgress()
        XCTAssertNotNil(progress)
        XCTAssertEqual(progress?.completed, 25)
        XCTAssertEqual(progress?.total, 100)
    }
    
     func testCalculateProgress_MultipleMilestones() {
           // Test: progress is calculated correctly with multiple milestones
          let milestone1 = Milestone(definition: milestoneDefinition, status: .complete)
         let milestone2 = Milestone(definition: milestoneDefinition2, status: .complete)
        let milestone3 = Milestone(definition: milestoneDefinition3, status: .notstarted)
        
          feature.milestones = [milestone1, milestone2, milestone3]
         feature.updateMilestones()
         feature.invalidateProgress()

          let progress = feature.calculateProgress()
           XCTAssertNotNil(progress)
           XCTAssertEqual(progress?.completed, 60)
           XCTAssertEqual(progress?.total, 100)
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
    
    func testRemarks() {
        let note = Note(text: "Test Note")
        feature.remarks = [note]
        XCTAssertEqual(feature.remarks?.first, note)
    }
    
    func testExtensionElements() {
         feature.extensionElements = ["test":"value"]
          XCTAssertEqual(feature.extensionElements?["test"], "value")
    }
    
    func testBaseAttributes() {
        let baseAttributes = BaseAttributes(name: "Test Attributes")
        feature.baseAttributes = baseAttributes
          XCTAssertEqual(feature.baseAttributes, baseAttributes)
    }
    
    func testDueDate_MilestoneExists() {
        let plannedDate = Calendar.current.date(byAdding: .day, value: 7, to: Date())!
        let milestone = Milestone(planned: plannedDate, definition: milestoneDefinition)
        feature.milestones = [milestone]
          XCTAssertEqual(DateFormatter.iso8601.string(from: feature.dueDate), DateFormatter.iso8601.string(from: plannedDate))
    }
    
    func testDueDate_MilestoneDoesNotExist() {
          let targetDate =  Calendar.current.date(byAdding: .day, value: 7, to: Date())!
         let formattedDate = DateFormatter.iso8601.string(from: targetDate)
        activity.target = formattedDate
        XCTAssertEqual(DateFormatter.iso8601.string(from: feature.dueDate), formattedDate)
    }
}
