import XCTest
@testable import Features
import SwiftUI
import UniformTypeIdentifiers

final class FeaturesDocumentTests: XCTestCase {
    var document: FeaturesDocument!
    var undoManager: UndoManager!
    var nodeFactory: FDDNodeFactory!

    override func setUp() {
        super.setUp()
        nodeFactory = ConcreteFDDNodeFactory()
        document = FeaturesDocument(nodeFactory: nodeFactory)
        undoManager = UndoManager()
        document.undoManager = undoManager
    }
    
    override func tearDown() {
        document = nil
        undoManager = nil
        nodeFactory = nil
        super.tearDown()
    }
    
    func testInitialization() {
        XCTAssertNil(document.rootNode)
        XCTAssertEqual(document.unassignedFeatureManager.features.count, 0)
    }
    
    func testCreateProgramRootNode() {
        document.createRootNode(rootNodeType: .program)
        XCTAssertNotNil(document.rootNode)
        XCTAssertTrue(document.rootNode is Program)
        XCTAssertEqual(document.rootNode?.name, "New Program")
    }
    
    func testCreateProjectRootNode() {
        document.createRootNode(rootNodeType: .project)
        XCTAssertNotNil(document.rootNode)
        XCTAssertTrue(document.rootNode is Project)
        XCTAssertEqual(document.rootNode?.name, "New Project")
    }
    
    func testCreateInvalidRootNode() {
        document.createRootNode(rootNodeType: .feature)
        XCTAssertNil(document.rootNode)
    }
    
    func testCreateFeature() {
        document.createUnassignedFeature()
        XCTAssertEqual(document.unassignedFeatureManager.features.count, 1)
        let feature = document.unassignedFeatureManager.features.first!
        XCTAssertEqual(feature.name, "New Feature")
        XCTAssertTrue(document.unassignedFeatureManager.features.contains(where: { $0.id == feature.id }))
    }
    
    func testDeleteFeature() {
        document.createUnassignedFeature()
        let feature = document.unassignedFeatureManager.features.first!
        document.deleteUnassignedFeature(feature: feature)
        XCTAssertEqual(document.unassignedFeatureManager.features.count, 0)
        XCTAssertFalse(document.unassignedFeatureManager.features.contains(where: { $0.id == feature.id }))
    }
    
    func testAddProgramChild() {
        document.createRootNode(rootNodeType: .program)
        guard let parent = document.rootNode else {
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
        guard let program = document.rootNode else {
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
        let subject = document.addChild(to: aspectNode, ofType: .subject)
        let activity = document.addChild(to: subject, ofType: .activity)
        let feature = document.addChild(to: activity, ofType: .feature)
        guard let featureNode = feature as? Feature else {
            XCTFail("Failed to create Feature node")
            return
        }
        XCTAssertNotNil(featureNode.parent)
        XCTAssertEqual(featureNode.parent?.id, activity.id)
        XCTAssertTrue(activity.children.contains(where: { $0.id == featureNode.id }))
        let parentAspect = featureNode.getParent(ofType: Aspect.self)
        XCTAssertNotNil(parentAspect)
        XCTAssertNotNil(parentAspect?.info)
        guard let parentDefinitions = parentAspect?.info?.milestoneDefinitions else {
            XCTFail("Parent Aspect should have milestone definitions")
            return
        }
        XCTAssertNotNil(featureNode.milestones)
        XCTAssertEqual(featureNode.milestones?.count, parentDefinitions.count)
    }
    
    func testAddSubjectChild() {
        document.createRootNode(rootNodeType: .program)
        guard let program = document.rootNode else {
            XCTFail("Root node not created")
            return
        }
        let project = document.addChild(to: program, ofType: .project)
        let aspect = document.addChild(to: project, ofType: .aspect)
        let subject = document.addChild(to: aspect, ofType: .subject)
        XCTAssertEqual(subject.name, "New Subject")
        XCTAssertEqual(subject.parent?.id, aspect.id)
        XCTAssertTrue(aspect.children.contains(where: { $0.id == subject.id }))
    }
    
    func testSnapshotCreation() throws {
        document.createRootNode(rootNodeType: .program)
        document.createUnassignedFeature()
        let feature = document.unassignedFeatureManager.features.first!
        let snapshot = try document.snapshot(contentType: UTType.featuresDocument)
        XCTAssertNotNil(snapshot.rootNode)
        XCTAssertEqual(snapshot.unassignedFeatures.count, 1)
        XCTAssertEqual(snapshot.unassignedFeatures.first?.id, feature.id)
    }
}
