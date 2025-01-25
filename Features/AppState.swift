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

    internal func load() {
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
         selectedNodeId = document?.appState.rootNode?.id
         updateSelectedNode()
    }

    func selectNode(node: FDDNode?) {
        selectedNodeId = node?.id
        updateSelectedNode()
    }

    func addChild(to parent: FDDNode, ofType childType: NodeType) {
        guard let document = document else { return }
        let newNode = document.addChild(to: parent, ofType: childType)
        document.undoManager?.registerUndo(withTarget: self) { target in
            parent.removeChild(newNode)
            target.selectedNodeId = parent.id
            target.updateSelectedNode()
        }
        selectedNodeId = newNode.id
        updateSelectedNode()
    }

    func deleteNode(node: FDDNode) {
         guard let parent = node.parent ?? rootNode else { return }
        guard let index = parent.children.firstIndex(where: { $0.id == node.id }) else {
            print("Node not found in parent's children, not deleting: \(node.name)")
            return
        }
        let oldNode = parent.children[index]
        let oldSelectedNodeId = selectedNodeId
        
        parent.removeChild(node)
        
        // if the node being deleted was selected, clear it
        if selectedNodeId == node.id {
            selectedNodeId = parent.id
        }
       
       
        updateSelectedNode()

        document?.undoManager?.registerUndo(withTarget: self) { target in
            parent.addChild(oldNode)
            target.selectedNodeId = oldSelectedNodeId
            target.updateSelectedNode()
        }
    }

    func setTab(_ tab: Int) {
        selectedTab = tab
    }
}
