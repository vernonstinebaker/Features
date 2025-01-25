import Foundation
import SwiftUI
import UniformTypeIdentifiers
import Combine

class FeaturesDocument: ReferenceFileDocument {
    @Published var appState: AppState
    @Published var unassignedFeatures: [Feature] = []
    var undoManager: UndoManager?
    private var cancellables = Set<AnyCancellable>()

    static var readableContentTypes: [UTType] { [.featuresDocument] }
    static var writableContentTypes: [UTType] { [.featuresDocument] }

    init() {
        self.appState = AppState()
        self.appState.setDocument(self)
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
        }, unassignedFeatures: unassignedFeatures)
    }

    required init(configuration: ReadConfiguration) throws {
        self.appState = AppState()
        guard let data = configuration.file.regularFileContents else { return }
        let decoder = JSONDecoder()
        do {
            let snapshot = try decoder.decode(DocumentSnapshot.self, from: data)
            switch snapshot.rootNode {
            case .program(let program): appState.rootNode = program
            case .project(let project): appState.rootNode = project
            case .none: appState.rootNode = nil
            }
            unassignedFeatures = snapshot.unassignedFeatures
        } catch {
            appState.rootNode = try FDDNode.decodePolymorphic(from: data)
        }
        appState.setDocument(self)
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
    }

    func createFeature() -> Feature {
        let newFeature = Feature(name: "New Feature")
        let index = unassignedFeatures.count
        unassignedFeatures.append(newFeature)
        registerUndoForAddFeature(newFeature, at: index)
        return newFeature
    }

    func deleteFeature(feature: Feature) {
        guard let index = unassignedFeatures.firstIndex(where: { $0.id == feature.id }) else { return }
        let removedFeature = unassignedFeatures.remove(at: index)
        registerUndoForDeleteFeature(removedFeature, at: index)
    }

    private func registerUndoForAddFeature(_ feature: Feature, at index: Int) {
        undoManager?.registerUndo(withTarget: self) { target in
            target.unassignedFeatures.remove(at: index)
            target.registerRedoForDeleteFeature(feature, at: index)
        }
    }

    private func registerRedoForDeleteFeature(_ feature: Feature, at index: Int) {
        undoManager?.registerUndo(withTarget: self) { target in
            target.unassignedFeatures.insert(feature, at: index)
            target.registerUndoForAddFeature(feature, at: index)
        }
    }

    private func registerUndoForDeleteFeature(_ feature: Feature, at index: Int) {
        undoManager?.registerUndo(withTarget: self) { target in
            target.unassignedFeatures.insert(feature, at: index)
            target.registerRedoForDeleteFeature(feature, at: index)
        }
    }
}

extension UTType {
    static var featuresDocument: UTType { UTType(exportedAs: "plus.agility.features") }
}
