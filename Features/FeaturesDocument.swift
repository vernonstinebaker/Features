import Foundation
import SwiftUI
import UniformTypeIdentifiers
import Combine

class FeaturesDocument: ReferenceFileDocument {
    @Published var appState: AppState
    var undoManager: UndoManager?
    @ObservedObject var unassignedFeatureManager: UnassignedFeatureManager
    private var cancellables = Set<AnyCancellable>()
    internal let nodeFactory: FDDNodeFactory

    static var readableContentTypes: [UTType] { [.featuresDocument] }
    static var writableContentTypes: [UTType] { [.featuresDocument] }

    init(nodeFactory: FDDNodeFactory = ConcreteFDDNodeFactory()) {
        self.nodeFactory = nodeFactory
        self.appState = AppState()
        self.undoManager = UndoManager()
        self.unassignedFeatureManager = UnassignedFeatureManager(undoManager: undoManager)
        self.appState.setDocument(self)
        UndoManagerSingleton.shared.setUndoManager(self.undoManager)
    }

    struct DocumentSnapshot: Codable {
        var rootNode: RootNode?
        var unassignedFeatures: [Feature]
    }

    typealias Snapshot = DocumentSnapshot

    func snapshot(contentType: UTType) throws -> Snapshot {
        DocumentSnapshot(rootNode: appState.rootNode.map { node in
            switch node.type {
            case .program: return .program(node as! Program)
            case .project: return .project(node as! Project)
            default: fatalError("Unsupported root node type")
            }
        }, unassignedFeatures: unassignedFeatureManager.features)
    }

    required init(configuration: ReadConfiguration) throws {
        self.nodeFactory = ConcreteFDDNodeFactory()
        self.appState = AppState()
        self.undoManager = UndoManager()
        self.unassignedFeatureManager = UnassignedFeatureManager(undoManager: undoManager)
        self.appState.setDocument(self)
        guard let data = configuration.file.regularFileContents else { return }
        let decoder = JSONDecoder()
        do {
            let snapshot = try decoder.decode(DocumentSnapshot.self, from: data)
            switch snapshot.rootNode {
            case .program(let program): appState.rootNode = program
            case .project(let project): appState.rootNode = project
            case .none: appState.rootNode = nil
            }
            unassignedFeatureManager.setFeatures(newFeatures: snapshot.unassignedFeatures)
        } catch {
            do {
                appState.rootNode = try FDDNode.decodePolymorphic(from: data)
            } catch {
                print("Failed to decode document: \(error)")
            }
        }

        self.appState.undoManager = self.undoManager

        if let rootNode = appState.rootNode {
            setUndoManager(for: rootNode)
        }
    }

    func fileWrapper(snapshot: Snapshot, configuration: WriteConfiguration) throws -> FileWrapper {
        let data = try JSONEncoder().encode(snapshot)
        undoManager?.registerUndo(withTarget: self) { _ in }
        undoManager?.setActionIsDiscardable(true)
        return FileWrapper(regularFileWithContents: data)
    }

    func createRootNode(rootNodeType: NodeType) {
        guard rootNodeType.canBeRoot else { return }
        let rootNode: FDDNode = rootNodeType == .program ? Program(name: "New Program") : Project(name: "New Project")
        appState.rootNode = rootNode
        appState.selectedNode = rootNode

        setUndoManager(for: rootNode)

        undoManager?.registerUndo(withTarget: self) { target in
            target.appState.rootNode = nil
            target.appState.selectedNode = nil
        }
    }

    func createUnassignedFeature() {
        unassignedFeatureManager.createFeature()
    }

    func deleteUnassignedFeature(feature: Feature) {
        unassignedFeatureManager.deleteFeature(feature: feature)
    }

    private func setUndoManager(for node: FDDNode) {
        for child in node.children {
            setUndoManager(for: child)
        }
    }

    func moveFeatures(from indices: IndexSet, to offset: Int) {
        unassignedFeatureManager.moveFeature(fromOffsets: indices, toOffset: offset)
    }

    func moveFeatureToActivity(feature: Feature, activity: Activity) {
        guard let originalIndex = unassignedFeatureManager.features.firstIndex(of: feature) else { return }
        
        let milestoneDefinitions = getMilestoneDefinitions(for: activity)
        registerUndoForMoveFeatureToActivity(feature: feature, activity: activity, originalIndex: originalIndex)
        
        unassignedFeatureManager.removeFeature(feature: feature)
        feature.milestones = milestoneDefinitions.map { Milestone(id: UUID(), planned: Date(), definition: $0, status: .notStarted, actual: nil) }
        
        feature.displayOrder = (activity.features?.count ?? 0)
        activity.addChild(feature)
        appState.objectWillChange.send()
    }

    func deleteNode(node: FDDNode, appState: AppState) {
        guard let parent = node.parent ?? appState.rootNode else { return }
        guard let index = parent.children.firstIndex(where: { $0.id == node.id }) else { return }
        let oldNode = parent.children[index]
        let oldSelectedNodeId = appState.selectedNodeId

        parent.removeChild(node)

        if appState.selectedNodeId == node.id {
            appState.selectedNodeId = parent.id
        }

        appState.updateSelectedNode()

        undoManager?.registerUndo(withTarget: self) { target in
            parent.addChild(oldNode)
            target.appState.selectedNodeId = oldSelectedNodeId
            target.appState.updateSelectedNode()
        }
    }

    func addChild(to parent: FDDNode, ofType childType: NodeType, appState: AppState) {
        let newNode = nodeFactory.createNode(ofType: childType, parent: parent)

        undoManager?.registerUndo(withTarget: self) { target in
            parent.removeChild(newNode)
            target.appState.selectedNode = parent
        }

        parent.addChild(newNode)
        appState.selectedNodeId = newNode.id
        appState.updateSelectedNode()
    }

    func loadAppState() {
        appState.rootNode = appState.document?.appState.rootNode
        appState.selectedNodeId = appState.document?.appState.selectedNode?.id
        appState.updateSelectedNode()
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
