import Foundation
import SwiftUI
import UniformTypeIdentifiers
import Combine

class FeaturesDocument: ReferenceFileDocument {
    @Published var rootNode: FDDNode?
    var undoManager: UndoManager?
    @ObservedObject var unassignedFeatureManager: UnassignedFeatureManager
    private var cancellables = Set<AnyCancellable>()
    internal let nodeFactory: FDDNodeFactory

    static var readableContentTypes: [UTType] { [.featuresDocument] }
    static var writableContentTypes: [UTType] { [.featuresDocument] }

    init(nodeFactory: FDDNodeFactory = ConcreteFDDNodeFactory()) {
        self.nodeFactory = nodeFactory
        self.rootNode = nil
        self.undoManager = UndoManager()
        self.unassignedFeatureManager = UnassignedFeatureManager(undoManager: undoManager)
        UndoManagerSingleton.shared.setUndoManager(self.undoManager)
    }

    struct DocumentSnapshot: Codable {
        var rootNode: RootNode?
        var unassignedFeatures: [Feature]
    }

    typealias Snapshot = DocumentSnapshot

    func snapshot(contentType: UTType) throws -> Snapshot {
        DocumentSnapshot(rootNode: rootNode.map { node in
            switch node.type {
            case .program: return .program(node as! Program)
            case .project: return .project(node as! Project)
            default: fatalError("Unsupported root node type")
            }
        }, unassignedFeatures: unassignedFeatureManager.features)
    }

    required init(configuration: ReadConfiguration) throws {
        self.nodeFactory = ConcreteFDDNodeFactory()
        self.rootNode = nil
        self.undoManager = UndoManager()
        self.unassignedFeatureManager = UnassignedFeatureManager(undoManager: undoManager)
        guard let data = configuration.file.regularFileContents else { return }
        let decoder = JSONDecoder()
        do {
            let snapshot = try decoder.decode(DocumentSnapshot.self, from: data)
            switch snapshot.rootNode {
            case .program(let program): rootNode = program
            case .project(let project): rootNode = project
            case .none: rootNode = nil
            }
            unassignedFeatureManager.setFeatures(newFeatures: snapshot.unassignedFeatures)
        } catch {
            do {
                rootNode = try FDDNode.decodePolymorphic(from: data)
            } catch {
                print("Failed to decode document: \(error)")
            }
        }
        if let rootNode = rootNode {
            setUndoManager(for: rootNode)
        }
        UndoManagerSingleton.shared.setUndoManager(self.undoManager)
    }

    func fileWrapper(snapshot: Snapshot, configuration: WriteConfiguration) throws -> FileWrapper {
        let data = try JSONEncoder().encode(snapshot)
        undoManager?.registerUndo(withTarget: self) { _ in }
        undoManager?.setActionIsDiscardable(true)
        return FileWrapper(regularFileWithContents: data)
    }

    // Moved from FeaturesDocument+Extensions.swift
    func addChild(to parent: FDDNode, ofType childType: NodeType) -> FDDNode {
        let newNode = nodeFactory.createNode(ofType: childType, parent: parent)
        undoManager?.registerUndo(withTarget: self) { target in
            parent.removeChild(newNode)
            target.rootNode = target.rootNode // Trigger update if needed
        }
        parent.addChild(newNode)
        objectWillChange.send()
        return newNode
    }

    // Moved from FeaturesDocument+Extensions.swift
    func save(_ sender: Any?) throws {
        NSDocumentController.shared.currentDocument?.save(sender)
        DocumentDirtyTracker.shared.reset()
    }

    func createRootNode(rootNodeType: NodeType) {
        guard rootNodeType.canBeRoot else { return }
        let rootNode: FDDNode = rootNodeType == .program ? Program(name: "New Program") : Project(name: "New Project")
        self.rootNode = rootNode
        setUndoManager(for: rootNode)
        undoManager?.registerUndo(withTarget: self) { target in
            target.rootNode = nil
        }
        objectWillChange.send() // Added for Recommendation #1
    }

    func createUnassignedFeature() {
        unassignedFeatureManager.createFeature()
        objectWillChange.send() // Added for Recommendation #1
    }

    func deleteUnassignedFeature(feature: Feature) {
        unassignedFeatureManager.deleteFeature(feature: feature)
        objectWillChange.send() // Added for Recommendation #1
    }

    private func setUndoManager(for node: FDDNode) {
        for child in node.children {
            setUndoManager(for: child)
        }
    }

    func moveFeatures(from indices: IndexSet, to offset: Int) {
        unassignedFeatureManager.moveFeature(fromOffsets: indices, toOffset: offset)
        objectWillChange.send()
    }

    func moveFeatureToActivity(feature: Feature, activity: Activity) {
        guard let originalIndex = unassignedFeatureManager.features.firstIndex(of: feature) else { return }
        let milestoneDefinitions = getMilestoneDefinitions(for: activity)
        registerUndoForMoveFeatureToActivity(feature: feature, activity: activity, originalIndex: originalIndex)
        unassignedFeatureManager.removeFeature(feature: feature)
        feature.milestones = milestoneDefinitions.map { Milestone(id: UUID(), planned: Date(), definition: $0, status: .notStarted, actual: nil) }
        feature.displayOrder = (activity.features?.count ?? 0)
        activity.addChild(feature)
        objectWillChange.send()
    }

    func deleteNode(node: FDDNode) {
        guard let parent = node.parent ?? rootNode else { return }
        guard let index = parent.children.firstIndex(where: { $0.id == node.id }) else { return }
        let oldNode = parent.children[index]
        parent.removeChild(node)
        undoManager?.registerUndo(withTarget: self) { target in
            parent.addChild(oldNode)
        }
        objectWillChange.send() // Added for Recommendation #1
    }

    private func getMilestoneDefinitions(for activity: Activity) -> [MilestoneDefinition] {
        guard let aspect = activity.getParent(ofType: Aspect.self), let definitions = aspect.info?.milestoneDefinitions else {
            return []
        }
        return definitions
    }

    private func registerUndoForMoveFeatureToActivity(feature: Feature, activity: Activity, originalIndex: Int) {
        undoManager?.registerUndo(withTarget: self) { target in
            if let activity = activity.parent?.children.first(where: { $0.id == activity.id }) as? Activity,
               let featureToRemove = activity.children.first(where: { $0.id == feature.id }) as? Feature {
                activity.removeChild(featureToRemove)
                activity.renumberFeatures()
            }
            target.unassignedFeatureManager.insertFeature(feature, at: originalIndex)
        }
    }
}

extension UTType {
    static var featuresDocument: UTType { UTType(exportedAs: "plus.agility.features") }
}
