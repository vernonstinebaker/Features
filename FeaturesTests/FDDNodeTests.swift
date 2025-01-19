import XCTest
@testable import Features

final class FDDNodeTests: XCTestCase {

    var rootNode: FDDNode!
    var childNode: FDDNode!

    override func setUp() {
        super.setUp()
        rootNode = Program(name: "Root")
        childNode = Project(name: "Child")
    }

    override func tearDown() {
        rootNode = nil
        childNode = nil
        super.tearDown()
    }

    // MARK: - Initialization Tests

    func testFDDNodeInitialization() {
        XCTAssertEqual(rootNode.name, "Root")
        XCTAssertEqual(rootNode.type, .program)
        XCTAssertTrue(rootNode.children.isEmpty)
        XCTAssertNil(rootNode.parent)
    }

    // MARK: - Child Management Tests

    func testAddChild() {
        rootNode.addChild(childNode)
        XCTAssertEqual(rootNode.children.count, 1)
        XCTAssertEqual(rootNode.children.first?.name, "Child")
        XCTAssertEqual(childNode.parent?.name, "Root")
    }

    func testRemoveChild() {
        rootNode.addChild(childNode)
        rootNode.removeChild(childNode)
        XCTAssertTrue(rootNode.children.isEmpty)
        XCTAssertNil(childNode.parent)
    }

    // MARK: - Progress Calculation Tests

    func testCalculateProgress_SingleMilestoneComplete() {
        // Test: Feature progress is calculated correctly when it has a single completed milestone
        let aspect = Aspect(name: "Aspect")
        let subject = Subject(name: "Subject")
        let activity = Activity(name: "Activity")
        let feature = Feature(name: "Feature")
        
        let milestoneDefinition = MilestoneDefinition(name: "Milestone", effort: 100)
        let milestone = Milestone(definition: milestoneDefinition, status: .complete)
        
         feature.milestones = [milestone]
         aspect.info = AspectInfo()
         aspect.info?.milestoneDefinitions = [milestoneDefinition]

        activity.addChild(feature)
        subject.addChild(activity)
        aspect.addChild(subject)
        childNode.addChild(aspect)
        rootNode.addChild(childNode)
        
        feature.invalidateProgress()


        // Calculate progress at each level
        let featureProgress = feature.calculateProgress()
        let activityProgress = activity.calculateProgress()
        let subjectProgress = subject.calculateProgress()
        let aspectProgress = aspect.calculateProgress()
        let projectProgress = childNode.calculateProgress()
        let programProgress = rootNode.calculateProgress()


        XCTAssertNotNil(featureProgress)
        XCTAssertEqual(featureProgress?.completed, 100)
        XCTAssertEqual(featureProgress?.total, 100)

        XCTAssertNotNil(activityProgress)
        XCTAssertEqual(activityProgress?.completed, 100)
        XCTAssertEqual(activityProgress?.total, 100)
        
        XCTAssertNotNil(subjectProgress)
        XCTAssertEqual(subjectProgress?.completed, 100)
        XCTAssertEqual(subjectProgress?.total, 100)
        
        XCTAssertNotNil(aspectProgress)
        XCTAssertEqual(aspectProgress?.completed, 100)
        XCTAssertEqual(aspectProgress?.total, 100)
        
        XCTAssertNotNil(projectProgress)
        XCTAssertEqual(projectProgress?.completed, 100)
        XCTAssertEqual(projectProgress?.total, 100)
        
        XCTAssertNotNil(programProgress)
        XCTAssertEqual(programProgress?.completed, 100)
        XCTAssertEqual(programProgress?.total, 100)
    }
    
     func testCalculateProgress_TwoMilestonesTwoFeatures() {
         // Test: Two milestones (40/60) and two features, one with both milestones complete, the other with only the first milestone complete.
           let aspect = Aspect(name: "Aspect")
           let subject = Subject(name: "Subject")
           let activity = Activity(name: "Activity")
           let feature1 = Feature(name: "Feature 1")
           let feature2 = Feature(name: "Feature 2")

        let milestoneDefinition1 = MilestoneDefinition(name: "Milestone 1", effort: 40)
           let milestoneDefinition2 = MilestoneDefinition(name: "Milestone 2", effort: 60)
           let milestone1 = Milestone(definition: milestoneDefinition1, status: .complete)
         let milestone2 = Milestone(definition: milestoneDefinition2, status: .complete)
         let milestone3 = Milestone(definition: milestoneDefinition1, status: .complete)
         
            feature1.milestones = [milestone1, milestone2]
           feature2.milestones = [milestone3]
         
         aspect.info = AspectInfo()
         aspect.info?.milestoneDefinitions = [milestoneDefinition1, milestoneDefinition2]

         activity.addChild(feature1)
         activity.addChild(feature2)
         subject.addChild(activity)
         aspect.addChild(subject)
         childNode.addChild(aspect)
         rootNode.addChild(childNode)

        feature1.invalidateProgress()
        feature2.invalidateProgress()

         // Calculate progress at each level
           let feature1Progress = feature1.calculateProgress()
           let feature2Progress = feature2.calculateProgress()
           let activityProgress = activity.calculateProgress()
        let subjectProgress = subject.calculateProgress()
          let aspectProgress = aspect.calculateProgress()
         let projectProgress = childNode.calculateProgress()
           let programProgress = rootNode.calculateProgress()


          XCTAssertNotNil(feature1Progress)
           XCTAssertEqual(feature1Progress?.completed, 100)
          XCTAssertEqual(feature1Progress?.total, 100)

           XCTAssertNotNil(feature2Progress)
          XCTAssertEqual(feature2Progress?.completed, 40)
          XCTAssertEqual(feature2Progress?.total, 100)

           XCTAssertNotNil(activityProgress)
           XCTAssertEqual(activityProgress?.completed, 140)
           XCTAssertEqual(activityProgress?.total, 200)

          XCTAssertNotNil(subjectProgress)
           XCTAssertEqual(subjectProgress?.completed, 140)
           XCTAssertEqual(subjectProgress?.total, 200)
           
           XCTAssertNotNil(aspectProgress)
          XCTAssertEqual(aspectProgress?.completed, 140)
           XCTAssertEqual(aspectProgress?.total, 200)

          XCTAssertNotNil(projectProgress)
         XCTAssertEqual(projectProgress?.completed, 140)
        XCTAssertEqual(projectProgress?.total, 200)
       
           XCTAssertNotNil(programProgress)
          XCTAssertEqual(programProgress?.completed, 140)
          XCTAssertEqual(programProgress?.total, 200)
    }
    
    func testCalculateProgress_TwoAspectsMultipleFeatures() {
            // Test: Two aspects with different milestone setups, each with multiple features and varying completion
            
            // Setup aspect1 (reuse from previous test)
            let aspect1 = Aspect(name: "Aspect 1")
            let subject1 = Subject(name: "Subject 1")
            let activity1 = Activity(name: "Activity 1")
            let feature1 = Feature(name: "Feature 1")
            let feature2 = Feature(name: "Feature 2")

            let milestoneDefinition1 = MilestoneDefinition(name: "Milestone 1", effort: 40)
            let milestoneDefinition2 = MilestoneDefinition(name: "Milestone 2", effort: 60)
            let milestone1 = Milestone(definition: milestoneDefinition1, status: .complete)
            let milestone2 = Milestone(definition: milestoneDefinition2, status: .complete)
            let milestone3 = Milestone(definition: milestoneDefinition1, status: .complete)
            
            feature1.milestones = [milestone1, milestone2]
            feature2.milestones = [milestone3]

             aspect1.info = AspectInfo()
            aspect1.info?.milestoneDefinitions = [milestoneDefinition1, milestoneDefinition2]
            
            activity1.addChild(feature1)
            activity1.addChild(feature2)
            subject1.addChild(activity1)
            aspect1.addChild(subject1)
            
            // Setup aspect2
           let aspect2 = Aspect(name: "Aspect 2")
            let subject2 = Subject(name: "Subject 2")
            let activity2 = Activity(name: "Activity 2")
            let feature3 = Feature(name: "Feature 3")
            let feature4 = Feature(name: "Feature 4")
           let feature5 = Feature(name: "Feature 5")

           let milestoneDefinition3a = MilestoneDefinition(name: "Milestone 3a", effort: 25)
            let milestoneDefinition3b = MilestoneDefinition(name: "Milestone 3b", effort: 50)
           let milestoneDefinition3c = MilestoneDefinition(name: "Milestone 3c", effort: 25)
           let milestone4 = Milestone(definition: milestoneDefinition3a, status: .complete)
            let milestone5 = Milestone(definition: milestoneDefinition3a, status: .complete)
           let milestone6 = Milestone(definition: milestoneDefinition3b, status: .complete)
           let milestone7 = Milestone(definition: milestoneDefinition3c, status: .complete)

            feature3.milestones = [milestone4]
            feature4.milestones = [milestone5, milestone6]
           feature5.milestones = [milestone7]
        
         aspect2.info = AspectInfo()
        aspect2.info?.milestoneDefinitions = [milestoneDefinition3a, milestoneDefinition3b, milestoneDefinition3c]

           activity2.addChild(feature3)
           activity2.addChild(feature4)
           activity2.addChild(feature5)
        subject2.addChild(activity2)
           aspect2.addChild(subject2)
          
        childNode.addChild(aspect1)
        childNode.addChild(aspect2)
        rootNode.addChild(childNode)

        feature1.invalidateProgress()
        feature2.invalidateProgress()
        feature3.invalidateProgress()
        feature4.invalidateProgress()
        feature5.invalidateProgress()

         // Calculate progress at each level
           let feature1Progress = feature1.calculateProgress()
           let feature2Progress = feature2.calculateProgress()
           let activity1Progress = activity1.calculateProgress()
        let subject1Progress = subject1.calculateProgress()
           let aspect1Progress = aspect1.calculateProgress()
          
           let feature3Progress = feature3.calculateProgress()
           let feature4Progress = feature4.calculateProgress()
        let feature5Progress = feature5.calculateProgress()
           let activity2Progress = activity2.calculateProgress()
        let subject2Progress = subject2.calculateProgress()
           let aspect2Progress = aspect2.calculateProgress()
          
           let projectProgress = childNode.calculateProgress()
           let programProgress = rootNode.calculateProgress()

        XCTAssertNotNil(feature1Progress)
          XCTAssertEqual(feature1Progress?.completed, 100)
         XCTAssertEqual(feature1Progress?.total, 100)
         
           XCTAssertNotNil(feature2Progress)
          XCTAssertEqual(feature2Progress?.completed, 40)
          XCTAssertEqual(feature2Progress?.total, 100)

           XCTAssertNotNil(activity1Progress)
            XCTAssertEqual(activity1Progress?.completed, 140) // 100 + 40
          XCTAssertEqual(activity1Progress?.total, 200)
           
          XCTAssertNotNil(subject1Progress)
         XCTAssertEqual(subject1Progress?.completed, 140)
          XCTAssertEqual(subject1Progress?.total, 200)
        
          XCTAssertNotNil(aspect1Progress)
          XCTAssertEqual(aspect1Progress?.completed, 140)
          XCTAssertEqual(aspect1Progress?.total, 200)
        
        XCTAssertNotNil(feature3Progress)
        XCTAssertEqual(feature3Progress?.completed, 25)
        XCTAssertEqual(feature3Progress?.total, 100)
        
        XCTAssertNotNil(feature4Progress)
        XCTAssertEqual(feature4Progress?.completed, 75)
        XCTAssertEqual(feature4Progress?.total, 100)
        
        XCTAssertNotNil(feature5Progress)
        XCTAssertEqual(feature5Progress?.completed, 25)
        XCTAssertEqual(feature5Progress?.total, 100)

        XCTAssertNotNil(activity2Progress)
        XCTAssertEqual(activity2Progress?.completed, 125) // 25 + 75 + 25
        XCTAssertEqual(activity2Progress?.total, 300)

         XCTAssertNotNil(subject2Progress)
        XCTAssertEqual(subject2Progress?.completed, 125)
        XCTAssertEqual(subject2Progress?.total, 300)

          XCTAssertNotNil(aspect2Progress)
        XCTAssertEqual(aspect2Progress?.completed, 125)
        XCTAssertEqual(aspect2Progress?.total, 300)

        XCTAssertNotNil(projectProgress)
         XCTAssertEqual(projectProgress?.completed, 265) // 140 + 125
        XCTAssertEqual(projectProgress?.total, 500) // 200 + 300
      
        XCTAssertNotNil(programProgress)
        XCTAssertEqual(programProgress?.completed, 265) // 140 + 125
        XCTAssertEqual(programProgress?.total, 500) // 200 + 300
    }
    
    // MARK: - Polymorphic Decoding Tests

    func testDecodePolymorphic() throws {
        let json = """
        {
            "id": "\(UUID().uuidString)",
            "name": "Test Node",
            "type": "Program",
             "projects": [],
            "children": []
        }
        """.data(using: .utf8)!

        let node = try FDDNode.decodePolymorphic(from: json)
        XCTAssertEqual(node.name, "Test Node")
        XCTAssertEqual(node.type, .program)
         XCTAssertTrue((node as? Program)?.projects.isEmpty ?? false)
    }
    
    func testInvalidateProgress() {
        rootNode.invalidateProgress()
        XCTAssertTrue(rootNode.shouldRecalculateProgress)
    }
}
