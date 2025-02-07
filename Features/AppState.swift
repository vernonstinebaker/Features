import Foundation
import SwiftUI
import Combine

class AppState: ObservableObject {
    @Published var rootNode: FDDNode?
    @Published var selectedNode: FDDNode?
    @Published var selectedTab: Int = 0
    @Published var unassignedFeatures: [Feature] = []
    
    var undoManager: UndoManager?
    private var documentManager: DocumentManager?
    weak var document: FeaturesDocument?
    private var cancellables = Set<AnyCancellable>()
    var selectedNodeId: UUID?

    init() { }

    func setDocument(_ document: FeaturesDocument) {
        self.document = document
        self.documentManager = DocumentManager(document: document)
        self.undoManager = document.undoManager
        setupSubscribers()
        load()
    }

    private func setupSubscribers() {
        document?.$appState
            .receive(on: DispatchQueue.main)
            .sink { [weak self] updatedAppState in
                self?.rootNode = updatedAppState.rootNode
                self?.selectedNodeId = updatedAppState.selectedNode?.id
                self?.updateSelectedNode()
            }
            .store(in: &cancellables)

        document?.$unassignedFeatures
            .receive(on: DispatchQueue.main)
            .sink { [weak self] updatedFeatures in
                self?.unassignedFeatures = updatedFeatures
            }
            .store(in: &cancellables)
    }

    internal func load() {
        documentManager?.loadAppState()
        rootNode = document?.appState.rootNode
        selectedNodeId = document?.appState.selectedNode?.id
        updateSelectedNode()
        unassignedFeatures = document?.unassignedFeatures ?? []
    }

    func updateSelectedNode() {
        if let rootNode = rootNode, let selectedNodeId = selectedNodeId {
            selectedNode = findNode(with: selectedNodeId, in: rootNode)
        } else {
            selectedNode = nil
        }
    }

    internal func findNode(with id: UUID, in node: FDDNode) -> FDDNode? {
        if node.id == id {
            return node
        }
        for child in node.children {
            if let found = findNode(with: id, in: child) {
                return found
            }
        }
        return nil
    }

    func createRootNode(rootNodeType: NodeType) {
        documentManager?.createRootNode(rootNodeType: rootNodeType)
         selectedNodeId = document?.appState.rootNode?.id
        updateSelectedNode()
    }

    func selectNode(node: FDDNode?) {
        selectedNodeId = node?.id
        updateSelectedNode()
    }

    func addChild(to parent: FDDNode, ofType childType: NodeType) {
        documentManager?.addChild(to: parent, ofType: childType, appState: self)
        updateSelectedNode()
    }

    func deleteNode(node: FDDNode) {
         documentManager?.deleteNode(node: node, appState: self)
    }

    func setTab(_ tab: Int) {
        selectedTab = tab
    }
    
    func getUndoManager() -> UndoManager? {
           return undoManager
       }
}
