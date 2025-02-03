import XCTest
import SwiftUI
import UniformTypeIdentifiers
@testable import Features

class FeaturesDocumentTests: XCTestCase {
    var document: FeaturesDocument!
    var undoManager: UndoManager!

    override func setUp() {
        super.setUp()
        document = FeaturesDocument()
        undoManager = UndoManager()
    }
    
    override func tearDown() {
        document = nil
        undoManager = nil
        super.tearDown()
    }
    
    func testInitialization() {
        XCTAssertNotNil(document)
        XCTAssertNotNil(document.appState)
        XCTAssertEqual(document.unassignedFeatures.count, 0)
    }
    
    func testCreateProgramRootNode() {
        document.createRootNode(rootNodeType: .program)
        
        XCTAssertNotNil(document.appState.rootNode)
        XCTAssertTrue(document.appState.rootNode is Program)
        XCTAssertEqual(document.appState.rootNode?.name, "New Program")
    }
    
    func testCreateProjectRootNode() {
        document.createRootNode(rootNodeType: .project)
        
        XCTAssertNotNil(document.appState.rootNode)
        XCTAssertTrue(document.appState.rootNode is Project)
        XCTAssertEqual(document.appState.rootNode?.name, "New Project")
    }
    
    func testCreateInvalidRootNode() {
        document.createRootNode(rootNodeType: .feature)
        
        XCTAssertNil(document.appState.rootNode)
    }
    
    func testCreateFeature() {
        let feature = document.createUnassignedFeature()
        
        XCTAssertEqual(document.unassignedFeatures.count, 1)
        XCTAssertEqual(feature.name, "New Feature")
        XCTAssertTrue(document.unassignedFeatures.contains(where: { $0.id == feature.id }))
    }
    
    func testDeleteFeature() {
        let feature = document.createUnassignedFeature()
        document.deleteUnassignedFeature(feature: feature)
        
        XCTAssertEqual(document.unassignedFeatures.count, 0)
        XCTAssertFalse(document.unassignedFeatures.contains(where: { $0.id == feature.id }))
    }
    
    func testAddProgramChild() {
        document.createRootNode(rootNodeType: .program)
        guard let parent = document.appState.rootNode else {
            XCTFail("Root node not created")
            return
        }
        
        let child = document.addChild(to: parent, ofType: .project)
        
        XCTAssertTrue(child is Project)
        XCTAssertEqual(child.name, "New Project")
        XCTAssertEqual(child.parent?.id, parent.id)
        XCTAssertTrue(parent.children.contains(where: { $0.id == child.id }))
    }
    
    func testAddFeatureChildWithAspectParent() {
        document.createRootNode(rootNodeType: .program)
        guard let program = document.appState.rootNode else {
            XCTFail("Root node not created")
            return
        }
        
        let project = document.addChild(to: program, ofType: .project)
        let aspect = document.addChild(to: project, ofType: .aspect)
        
        guard let aspectNode = aspect as? Aspect else {
            XCTFail("Failed to create Aspect node")
            return
        }
        
        aspectNode.info = AspectInfo()
        aspectNode.info?.milestoneDefinitions = MilestoneDefinition.defaultMilestones
        
        guard let definitions = aspectNode.info?.milestoneDefinitions else {
            XCTFail("Milestone definitions should not be nil")
            return
        }
        
        XCTAssertEqual(definitions.count, 6, "Should have 6 milestone definitions")
        
        let subject = document.addChild(to: aspectNode, ofType: .subject)
        let activity = document.addChild(to: subject, ofType: .activity)
        let feature = document.addChild(to: activity, ofType: .feature)
        
        guard let featureNode = feature as? Feature else {
            XCTFail("Failed to create Feature node")
            return
        }
        
        // Initialize milestones after the feature is in the hierarchy
        if let parentAspect = featureNode.findParentAspect(),
           let definitions = parentAspect.info?.milestoneDefinitions {
            featureNode.milestones = definitions.map { definition in
                Milestone(planned: Date(), definition: definition)
            }
        }
        
        XCTAssertNotNil(featureNode.parent, "Feature should have a parent")
        XCTAssertEqual(featureNode.parent?.id, activity.id)
        XCTAssertTrue(activity.children.contains(where: { $0.id == featureNode.id }))
        
        let parentAspect = featureNode.findParentAspect()
        XCTAssertNotNil(parentAspect, "Feature should have a parent Aspect")
        XCTAssertNotNil(parentAspect?.info, "Parent Aspect should have info")
        
        guard let parentDefinitions = parentAspect?.info?.milestoneDefinitions else {
            XCTFail("Parent Aspect should have milestone definitions")
            return
        }
        
        XCTAssertNotNil(featureNode.milestones, "Feature should have milestones")
        XCTAssertEqual(featureNode.milestones?.count, parentDefinitions.count, "Feature should have same number of milestones as definitions")
    }
    
    func testAddSubjectChild() {
        document.createRootNode(rootNodeType: .program)
        guard let program = document.appState.rootNode else {
            XCTFail("Root node not created")
            return
        }
        
        let project = document.addChild(to: program, ofType: .project)
        let aspect = document.addChild(to: project, ofType: .aspect)
        let subject = document.addChild(to: aspect, ofType: .subject)
        
        XCTAssertTrue(subject is Subject)
        XCTAssertEqual(subject.name, "New Subject")
        XCTAssertEqual(subject.parent?.id, aspect.id)
        XCTAssertTrue(aspect.children.contains(where: { $0.id == subject.id }))
    }
    
    func testSnapshotCreation() throws {
        document.createRootNode(rootNodeType: .program)
        let feature = document.createUnassignedFeature()
        
        let snapshot = try document.snapshot(contentType: UTType.featuresDocument)
        
        XCTAssertNotNil(snapshot.rootNode)
        XCTAssertEqual(snapshot.unassignedFeatures.count, 1)
        XCTAssertEqual(snapshot.unassignedFeatures.first?.id, feature.id)
    }
}
