import XCTest
@testable import Features

final class FDDNodeTests: XCTestCase {

    var rootNode: FDDNode!
    var childNode: FDDNode!
    var undoManager: UndoManager!

    override func setUp() {
        super.setUp()
        rootNode = Program(name: "Root")
        childNode = Project(name: "Child")
        undoManager = UndoManager()
    }

    override func tearDown() {
        rootNode = nil
        childNode = nil
        undoManager = nil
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
        
        feature.calculateProgress()


        // Calculate progress at each level
        let featureProgress = feature.progress
        let activityProgress = activity.progress
        let subjectProgress = subject.progress
        let aspectProgress = aspect.progress
        let projectProgress = childNode.progress
        let programProgress = rootNode.progress


        XCTAssertNotNil(featureProgress)
        if let featureProgress = featureProgress {
           XCTAssertEqual(featureProgress.completed, 100)
        } else {
            XCTFail("progress should not be nil")
        }

        XCTAssertNotNil(activityProgress)
         if let activityProgress = activityProgress {
           XCTAssertEqual(activityProgress.completed, 100)
         } else {
           XCTFail("progress should not be nil")
       }
        
        XCTAssertNotNil(subjectProgress)
        if let subjectProgress = subjectProgress {
          XCTAssertEqual(subjectProgress.completed, 100)
        }  else {
              XCTFail("progress should not be nil")
          }
        
        XCTAssertNotNil(aspectProgress)
        if let aspectProgress = aspectProgress {
           XCTAssertEqual(aspectProgress.completed, 100)
        } else {
            XCTFail("progress should not be nil")
        }
        
        XCTAssertNotNil(projectProgress)
        if let projectProgress = projectProgress {
            XCTAssertEqual(projectProgress.completed, 100)
        } else {
            XCTFail("progress should not be nil")
        }
        
        XCTAssertNotNil(programProgress)
        if let programProgress = programProgress {
            XCTAssertEqual(programProgress.completed, 100)
        } else {
             XCTFail("progress should not be nil")
         }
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

        feature1.calculateProgress()
         feature2.calculateProgress()

         // Calculate progress at each level
           let feature1Progress = feature1.progress
           let feature2Progress = feature2.progress
           let activityProgress = activity.progress
        let subjectProgress = subject.progress
          let aspectProgress = aspect.progress
         let projectProgress = childNode.progress
           let programProgress = rootNode.progress


          XCTAssertNotNil(feature1Progress)
         if let feature1Progress = feature1Progress {
           XCTAssertEqual(feature1Progress.completed, 100)
         } else {
             XCTFail("progress should not be nil")
         }

           XCTAssertNotNil(feature2Progress)
        if let feature2Progress = feature2Progress {
           XCTAssertEqual(feature2Progress.completed, 40)
        }  else {
            XCTFail("progress should not be nil")
        }

           XCTAssertNotNil(activityProgress)
        if let activityProgress = activityProgress {
            XCTAssertEqual(activityProgress.completed, 140)
        }  else {
            XCTFail("progress should not be nil")
        }

          XCTAssertNotNil(subjectProgress)
        if let subjectProgress = subjectProgress {
           XCTAssertEqual(subjectProgress.completed, 140)
        } else {
            XCTFail("progress should not be nil")
        }
           
           XCTAssertNotNil(aspectProgress)
        if let aspectProgress = aspectProgress {
           XCTAssertEqual(aspectProgress.completed, 140)
        } else {
            XCTFail("progress should not be nil")
        }

          XCTAssertNotNil(projectProgress)
        if let projectProgress = projectProgress {
            XCTAssertEqual(projectProgress.completed, 140)
        } else {
             XCTFail("progress should not be nil")
         }
       
           XCTAssertNotNil(programProgress)
        if let programProgress = programProgress {
           XCTAssertEqual(programProgress.completed, 140)
        } else {
             XCTFail("progress should not be nil")
        }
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

        feature1.calculateProgress()
        feature2.calculateProgress()
        feature3.calculateProgress()
        feature4.calculateProgress()
         feature5.calculateProgress()

         // Calculate progress at each level
           let feature1Progress = feature1.progress
           let feature2Progress = feature2.progress
           let activity1Progress = activity1.progress
        let subject1Progress = subject1.progress
           let aspect1Progress = aspect1.progress
          
           let feature3Progress = feature3.progress
           let feature4Progress = feature4.progress
        let feature5Progress = feature5.progress
           let activity2Progress = activity2.progress
        let subject2Progress = subject2.progress
           let aspect2Progress = aspect2.progress
          
           let projectProgress = childNode.progress
           let programProgress = rootNode.progress

        XCTAssertNotNil(feature1Progress)
         if let feature1Progress = feature1Progress {
            XCTAssertEqual(feature1Progress.completed, 100)
         } else {
            XCTFail("progress should not be nil")
         }
         
           XCTAssertNotNil(feature2Progress)
         if let feature2Progress = feature2Progress {
            XCTAssertEqual(feature2Progress.completed, 40)
         } else {
           XCTFail("progress should not be nil")
        }

           XCTAssertNotNil(activity1Progress)
        if let activity1Progress = activity1Progress {
             XCTAssertEqual(activity1Progress.completed, 140)
        } else {
             XCTFail("progress should not be nil")
        }
           
          XCTAssertNotNil(subject1Progress)
         if let subject1Progress = subject1Progress {
           XCTAssertEqual(subject1Progress.completed, 140)
         } else {
            XCTFail("progress should not be nil")
        }
        
          XCTAssertNotNil(aspect1Progress)
          if let aspect1Progress = aspect1Progress {
            XCTAssertEqual(aspect1Progress.completed, 140)
         }  else {
            XCTFail("progress should not be nil")
         }
        
        XCTAssertNotNil(feature3Progress)
         if let feature3Progress = feature3Progress {
           XCTAssertEqual(feature3Progress.completed, 25)
         } else {
              XCTFail("progress should not be nil")
         }
        
        XCTAssertNotNil(feature4Progress)
        if let feature4Progress = feature4Progress {
          XCTAssertEqual(feature4Progress.completed, 75)
         }  else {
            XCTFail("progress should not be nil")
         }
        
        XCTAssertNotNil(feature5Progress)
         if let feature5Progress = feature5Progress {
            XCTAssertEqual(feature5Progress.completed, 25)
         }  else {
            XCTFail("progress should not be nil")
        }

        XCTAssertNotNil(activity2Progress)
        if let activity2Progress = activity2Progress {
           XCTAssertEqual(activity2Progress.completed, 125)
        } else {
            XCTFail("progress should not be nil")
        }

         XCTAssertNotNil(subject2Progress)
        if let subject2Progress = subject2Progress {
           XCTAssertEqual(subject2Progress.completed, 125)
        } else {
             XCTFail("progress should not be nil")
         }

          XCTAssertNotNil(aspect2Progress)
        if let aspect2Progress = aspect2Progress {
            XCTAssertEqual(aspect2Progress.completed, 125)
        } else {
            XCTFail("progress should not be nil")
        }

        XCTAssertNotNil(projectProgress)
       if let projectProgress = projectProgress {
          XCTAssertEqual(projectProgress.completed, 265)
       } else {
             XCTFail("progress should not be nil")
        }
      
        XCTAssertNotNil(programProgress)
         if let programProgress = programProgress {
           XCTAssertEqual(programProgress.completed, 265)
        } else {
           XCTFail("progress should not be nil")
         }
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
}
