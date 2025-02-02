import Foundation
import SwiftUI
import UniformTypeIdentifiers
import Combine

class FeaturesDocument: ReferenceFileDocument {
    @Published var appState: AppState
    @Published var unassignedFeatures: [Feature] = []
    @Published var hasUnsavedChanges: Bool = false
    
    var undoManager: UndoManager?
    
    private var cancellables = Set<AnyCancellable>()
    
    static var readableContentTypes: [UTType] { [.featuresDocument] }
    static var writableContentTypes: [UTType] { [.featuresDocument] }
    
    init() {
        self.appState = AppState()
        self.undoManager = UndoManager()
        self.appState.setDocument(self)
        UndoManagerSingleton.shared.setUndoManager(self.undoManager)
        setUpAutosave()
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
             do {
                appState.rootNode = try FDDNode.decodePolymorphic(from: data)
            } catch {
                 print("Failed to decode document: \(error)")
             }
        }
        
        self.undoManager = UndoManager()
         self.appState.setDocument(self)
         self.appState.undoManager = self.undoManager
        
        if let rootNode = appState.rootNode {
             setUndoManager(for: rootNode)
        }
        
        setUpAutosave()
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
    
    func createFeature() -> Feature {
        let newFeature = Feature(name: "New Feature")
        unassignedFeatures.append(newFeature)
        undoManager?.registerUndo(withTarget: self) { target in
            target.unassignedFeatures.removeAll { $0.id == newFeature.id }
        }
        return newFeature
    }
    
    func deleteFeature(feature: Feature) {
        guard let index = unassignedFeatures.firstIndex(where: { $0.id == feature.id }) else { return }
        let deletedFeature = unassignedFeatures.remove(at: index)
        undoManager?.registerUndo(withTarget: self) { target in
            target.unassignedFeatures.insert(deletedFeature, at: index)
        }
    }
    
    private func setUndoManager(for node: FDDNode) {
        for child in node.children {
            setUndoManager(for: child)
        }
    }
    
    func moveFeatures(from indices: IndexSet, to offset: Int) {
         guard let undoManager = undoManager else { return }
         let oldFeatures = unassignedFeatures
         
         var updatedFeatures = unassignedFeatures
         updatedFeatures.move(fromOffsets: indices, toOffset: offset)
         for (index, feature) in updatedFeatures.enumerated() {
            feature.displayOrder = index
        }
         
         undoManager.registerUndo(withTarget: self) { target in
             target.unassignedFeatures = oldFeatures
             for (index, feature) in oldFeatures.enumerated() {
                feature.displayOrder = index
            }
         }
         unassignedFeatures = updatedFeatures
     }
    
    func moveFeatureToActivity(feature: Feature, activity: Activity) {
         guard let undoManager = undoManager else { return }
         
         var oldIndex: Int?
         if let index = unassignedFeatures.firstIndex(where: { $0.id == feature.id }) {
            oldIndex = index
         }
         
        let featureCopy = feature
         
         unassignedFeatures.removeAll { $0.id == feature.id }
         
         feature.displayOrder = (activity.features?.count ?? 0)
         activity.addChild(feature)
         
         undoManager.registerUndo(withTarget: self) { target in
            if let activity = activity.parent?.children.first(where: { $0.id == activity.id }) as? Activity,
                let feature = activity.children.first(where: { $0.id == featureCopy.id }) as? Feature {
                
                 activity.removeChild(feature)
                 activity.renumberFeatures()
            }
             
             if let oldIndex = oldIndex {
                featureCopy.milestones = nil
                target.unassignedFeatures.insert(featureCopy, at: oldIndex)
                 for (index, feature) in target.unassignedFeatures.enumerated() {
                     feature.displayOrder = index
                 }
                 if target.appState.selectedNode?.id == featureCopy.id {
                    target.appState.selectNode(node: activity)
                 }
            }
         }
    }
    
    private func setUpAutosave() {
        DocumentDirtyTracker.shared.$isDirty
//            .dropFirst()
            .sink { [weak self] isDirty in
                if isDirty {
                    self?.hasUnsavedChanges = true
                    // NSDocumentController.shared.currentDocument?.save(self)
                }
             }
            .store(in: &cancellables)
    }
}

extension FeaturesDocument {
    func handleUnsavedChanges() -> Bool {
        return hasUnsavedChanges
    }
    
    func save(_ sender: Any?) throws {
        NSDocumentController.shared.currentDocument?.save(sender)
        hasUnsavedChanges = false
        DocumentDirtyTracker.shared.reset()
    }
}
