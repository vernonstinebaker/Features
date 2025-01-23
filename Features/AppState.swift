import Foundation
import SwiftUI
import Combine

class AppState: ObservableObject {
    @Published var rootNode: FDDNode?
    @Published var selectedNode: FDDNode?
    @Published var selectedTab: Int = 0
    
    private var document: FeaturesDocument?
    private var cancellables = Set<AnyCancellable>()
    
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
                self?.selectedNode = updatedAppState.selectedNode
                self?.objectWillChange.send()
            }
            .store(in: &cancellables)
    }
    
    func createRootNode(rootNodeType: NodeType) {
        document?.createRootNode(rootNodeType: rootNodeType)
    }
    
    func selectNode(node: FDDNode?) {
        selectedNode = node
    }
    
    func addChild(to parent: FDDNode, ofType childType: NodeType) {
        guard let document = document else { return }
        let newNode = document.addChild(to: parent, ofType: childType)
        selectedNode = newNode
    }
    
    func deleteNode(node: FDDNode) {
        if let parent = node.parent {
            parent.removeChild(node)
            selectedNode = parent
        } else if rootNode?.id == node.id {
            rootNode = nil
            selectedNode = nil
        }
    }
    
    func setTab(_ tab: Int) {
        selectedTab = tab
    }
    
    func load() {
        rootNode = document?.appState.rootNode
        selectedNode = document?.appState.selectedNode
    }
}
