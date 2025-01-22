import Foundation
import SwiftUI
import Combine

class AppState: ObservableObject {
    @Published var rootNode: FDDNode?
    @Published var selectedNode: FDDNode?
    @Published var selectedTab: Int = 0
    var cancellables = Set<AnyCancellable>()
    
    init() {
        
    }
    
    func createRootNode(rootNodeType: NodeType, document: FeaturesDocument) {
        document.createRootNode(rootNodeType: rootNodeType)
        self.rootNode = document.appState.rootNode
        self.selectedNode = document.appState.selectedNode
    }
    
    func selectNode(node: FDDNode?) {
         self.selectedNode = node
    }
    
    func addChild(to parent: FDDNode, ofType childType: NodeType, document: FeaturesDocument) {
        let newNode = document.addChild(to: parent, ofType: childType)
        self.selectedNode = newNode
    }
    
    func deleteNode(node: FDDNode, document: FeaturesDocument) {
        if let parent = node.parent {
            parent.removeChild(node)
            self.selectedNode = parent // Shift focus to the parent
        } else if self.rootNode?.id == node.id {
            self.rootNode = nil
            self.selectedNode = nil // If the root node is deleted, clear the selection
        }
    }
    
    func setTab(_ tab: Int) {
        selectedTab = tab
    }
    
    func load(document: FeaturesDocument) {
        self.rootNode = document.appState.rootNode
        self.selectedNode = document.appState.selectedNode
    }
}
