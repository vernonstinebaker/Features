import Foundation
import SwiftUI
import Combine

class AppState: ObservableObject {
    @Published var rootNode: FDDNode?
    @Published var selectedNode: FDDNode?
    @Published var selectedTab: Int = 0
    @Published var unassignedFeatures: [Feature] = []
    weak var undoManager: UndoManager?
    private var document: FeaturesDocument?
    private var cancellables = Set<AnyCancellable>()
    private var selectedNodeId: UUID?

    init() {}

    func setDocument(_ document: FeaturesDocument) {
        self.document = document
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
                self?.objectWillChange.send()
            }
            .store(in: &cancellables)

        document?.$unassignedFeatures
            .receive(on: DispatchQueue.main)
            .sink { [weak self] updatedFeatures in
                self?.unassignedFeatures = updatedFeatures
                self?.objectWillChange.send()
            }
            .store(in: &cancellables)
    }

    private func load() {
        rootNode = document?.appState.rootNode
        selectedNodeId = document?.appState.selectedNode?.id
        updateSelectedNode()
        unassignedFeatures = document?.unassignedFeatures ?? []
    }

    private func updateSelectedNode() {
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
        document?.createRootNode(rootNodeType: rootNodeType)
    }

    func selectNode(node: FDDNode?) {
        selectedNodeId = node?.id
        updateSelectedNode()
    }

    func addChild(to parent: FDDNode, ofType childType: NodeType) {
        guard let document = document else { return }
        let newNode = document.addChild(to: parent, ofType: childType)
        selectedNodeId = newNode.id
        updateSelectedNode()
    }

    func deleteNode(node: FDDNode) {
        if let parent = node.parent {
//            let index = parent.children.firstIndex { $0.id == node.id }!
            
            // Register undo
            document?.undoManager?.registerUndo(withTarget: self) { target in
                parent.addChild(node)
                target.selectedNodeId = node.id
                target.updateSelectedNode()
            }
            
            parent.removeChild(node)
            selectedNodeId = parent.id
            updateSelectedNode()
            
        } else if rootNode?.id == node.id {
            let oldRoot = rootNode!
            
            // Register undo
            document?.undoManager?.registerUndo(withTarget: self) { target in
                target.rootNode = oldRoot
                target.selectedNodeId = oldRoot.id
                target.updateSelectedNode()
            }
            
            rootNode = nil
            selectedNodeId = nil
            selectedNode = nil
        }
    }

    func setTab(_ tab: Int) {
        selectedTab = tab
    }
}
