//
//  SupportingTypeTests.swift
//  Features
//
//  Created by Vernon Stinebaker on 1/24/25.
//


import XCTest
@testable import Features

final class SupportingTypeTests: XCTestCase {
    
    // MARK: - Milestone Tests
    
    func testMilestoneInitialization() {
        let definition = MilestoneDefinition(name: "Test Milestone", effort: 10)
         let milestone = Milestone(definition: definition)
        XCTAssertEqual(milestone.definition, definition)
        XCTAssertEqual(milestone.status, .notstarted)
    }
    
    func testMilestoneStatus() {
        let definition = MilestoneDefinition(name: "Test Milestone", effort: 10)
         var milestone = Milestone(definition: definition)
         milestone.status = .complete
          XCTAssertEqual(milestone.status, .complete)
    }
    
     func testMilestoneOverdue() {
        let definition = MilestoneDefinition(name: "Test Milestone", effort: 10)
         var milestone = Milestone(definition: definition)
         milestone.planned = Calendar.current.date(byAdding: .day, value: -1, to: Date())
         XCTAssertTrue(milestone.isOverdue)
     }
    
    func testMilestonePlanned() {
        let definition = MilestoneDefinition(name: "Test Milestone", effort: 10)
        let plannedDate = Calendar.current.date(byAdding: .day, value: 7, to: Date())!
        var milestone = Milestone(definition: definition)
        milestone.planned = plannedDate
        XCTAssertEqual(milestone.planned, plannedDate)
    }
    
    func testMilestoneActual() {
        let definition = MilestoneDefinition(name: "Test Milestone", effort: 10)
        let actualDate = Calendar.current.date(byAdding: .day, value: 7, to: Date())!
        var milestone = Milestone(definition: definition)
        milestone.actual = actualDate
        XCTAssertEqual(milestone.actual, actualDate)
    }
    
    func testMilestoneExtensionElements() {
        let definition = MilestoneDefinition(name: "Test Milestone", effort: 10)
        var milestone = Milestone(definition: definition)
        milestone.extensionElements = ["test": "value"]
        XCTAssertEqual(milestone.extensionElements?["test"], "value")
    }
    
    func testMilestoneBaseAttributes() {
        let definition = MilestoneDefinition(name: "Test Milestone", effort: 10)
        var milestone = Milestone(definition: definition)
          let baseAttributes = BaseAttributes(name: "Test Attributes")
           milestone.baseAttributes = baseAttributes
         XCTAssertEqual(milestone.baseAttributes, baseAttributes)
    }
    
    
    // MARK: - MilestoneDefinition Tests
    
     func testMilestoneDefinitionInitialization() {
           let milestoneDefinition = MilestoneDefinition(name: "Test Milestone", effort: 10)
         XCTAssertEqual(milestoneDefinition.name, "Test Milestone")
         XCTAssertEqual(milestoneDefinition.effort, 10)
     }
    
    func testMilestoneDefinitionDescription() {
        var milestoneDefinition = MilestoneDefinition(name: "Test Milestone", effort: 10)
        milestoneDefinition.description = "Test Description"
          XCTAssertEqual(milestoneDefinition.description, "Test Description")
    }
    
    func testMilestoneDefinitionExtensionElements() {
          var milestoneDefinition = MilestoneDefinition(name: "Test Milestone", effort: 10)
          milestoneDefinition.extensionElements = ["test":"value"]
          XCTAssertEqual(milestoneDefinition.extensionElements?["test"], "value")
    }
    
    func testMilestoneDefinitionBaseAttributes() {
        var milestoneDefinition = MilestoneDefinition(name: "Test Milestone", effort: 10)
        let baseAttributes = BaseAttributes(name: "Test Attributes")
        milestoneDefinition.baseAttributes = baseAttributes
         XCTAssertEqual(milestoneDefinition.baseAttributes, baseAttributes)
    }

    
    // MARK: - Note Tests
    
    func testNoteInitialization() {
         let note = Note(text: "Test Note")
        XCTAssertEqual(note.text, "Test Note")
    }
    
    func testNoteInitials() {
          var note = Note(text: "Test Note")
        note.initials = "XX"
        XCTAssertEqual(note.initials, "XX")
    }
    
     func testNoteExtensionElements() {
        var note = Note(text: "Test Note")
         note.extensionElements = ["test":"value"]
         XCTAssertEqual(note.extensionElements?["test"], "value")
     }
     
    func testNoteBaseAttributes() {
        var note = Note(text: "Test Note")
        let baseAttributes = BaseAttributes(name: "Test Attributes")
        note.baseAttributes = baseAttributes
         XCTAssertEqual(note.baseAttributes, baseAttributes)
     }
    
    func testNoteEntered() {
        var note = Note(text: "Test Note")
        let enteredDate = Calendar.current.date(byAdding: .day, value: 7, to: Date())!
        note.entered = enteredDate
         XCTAssertEqual(note.entered, enteredDate)
    }

     // MARK: - Progress Tests
     
    func testProgressInitialization() {
        let progress = Progress(completed: 50, total: 100)
         XCTAssertEqual(progress.completed, 50)
        XCTAssertEqual(progress.total, 100)
     }
     
    func testProgressMilestones() {
        let definition = MilestoneDefinition(name: "Test Milestone", effort: 10)
         let milestone = Milestone(definition: definition)
        let progress = Progress(milestones: [milestone])
         XCTAssertEqual(progress.milestones?.first, milestone)
     }
    
      func testUpdateProgress() {
        let definition = MilestoneDefinition(name: "Test Milestone", effort: 10)
          let milestone = Milestone(definition: definition, status: .complete)
          var progress = Progress(milestones: [milestone])
           progress.updateProgress(withDefinitions: [definition])
          XCTAssertEqual(progress.completed, 1)
      }

    // MARK: - FeatureStatus Tests
    
    func testFeatureStatusComplete() {
        XCTAssertTrue(FeatureStatus.complete.isComplete)
        XCTAssertFalse(FeatureStatus.notStarted.isComplete)
    }
    
    func testFeatureStatusActive() {
        XCTAssertTrue(FeatureStatus.inProgress.isActive)
          XCTAssertFalse(FeatureStatus.complete.isActive)
    }
    
    func testFeatureStatusCanProgress() {
        XCTAssertTrue(FeatureStatus.notStarted.canProgress)
        XCTAssertTrue(FeatureStatus.blocked.canProgress)
        XCTAssertTrue(FeatureStatus.deferred.canProgress)
         XCTAssertFalse(FeatureStatus.complete.canProgress)
         XCTAssertFalse(FeatureStatus.inProgress.canProgress)
         XCTAssertFalse(FeatureStatus.attention.canProgress)
         XCTAssertFalse(FeatureStatus.inactive.canProgress)
    }
    
    
    // MARK: - RootNode Tests
    
    func testRootNodeProgram() {
        let program = Program(name: "Test Program")
         let rootNode = RootNode.program(program)
        
         switch rootNode {
            case .program(let node):
                XCTAssertEqual(node.name, "Test Program")
           case .project:
               XCTFail("Expected a Program root node")
          }
    }
    
    func testRootNodeProject() {
        let project = Project(name: "Test Project")
         let rootNode = RootNode.project(project)
        
         switch rootNode {
            case .project(let node):
                 XCTAssertEqual(node.name, "Test Project")
             case .program:
                XCTFail("Expected a Project root node")
          }
    }
    
    // MARK: - NodeType Tests
    
    func testNodeTypeAllowedChildTypes() {
        XCTAssertEqual(NodeType.program.allowedChildTypes, [.project])
        XCTAssertEqual(NodeType.project.allowedChildTypes, [.aspect])
        XCTAssertEqual(NodeType.aspect.allowedChildTypes, [.subject])
        XCTAssertEqual(NodeType.subject.allowedChildTypes, [.activity])
        XCTAssertEqual(NodeType.activity.allowedChildTypes, [.feature])
        XCTAssertEqual(NodeType.feature.allowedChildTypes, [])
    }
    
    func testNodeTypeCanBeRoot() {
           XCTAssertTrue(NodeType.program.canBeRoot)
           XCTAssertTrue(NodeType.project.canBeRoot)
        XCTAssertFalse(NodeType.aspect.canBeRoot)
        XCTAssertFalse(NodeType.subject.canBeRoot)
        XCTAssertFalse(NodeType.activity.canBeRoot)
         XCTAssertFalse(NodeType.feature.canBeRoot)
    }
}