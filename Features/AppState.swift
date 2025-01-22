import Foundation
import SwiftUI
import Combine

class AppState: ObservableObject {
    @Published var rootNode: FDDNode?
    @Published var selectedNode: FDDNode?
    @Published var selectedTab: Int = 0
    
    private var document: FeaturesDocument?
    private var cancellables = Set<AnyCancellable>()
    
    init() { }
    
    func setDocument(_ document: FeaturesDocument) {
        self.document = document
        setupSubscribers()
    }
    
    private func setupSubscribers() {
        document?.$appState
            .receive(on: DispatchQueue.main)
            .sink { [weak self] updatedAppState in
                self?.rootNode = updatedAppState.rootNode
                self?.selectedNode = updatedAppState.selectedNode
                print("AppState synced from document appState")
                self?.objectWillChange.send()
            }
            .store(in: &cancellables)
    }
    
    func createRootNode(rootNodeType: NodeType) {
        guard let document = document else {
             print("Document not set in AppState")
           return
        }
        document.createRootNode(rootNodeType: rootNodeType)
       
        self.selectedNode = document.appState.selectedNode
    }
    
    func selectNode(node: FDDNode?) {
         self.selectedNode = node
    }
    
    func addChild(to parent: FDDNode, ofType childType: NodeType) {
        guard let document = document else {
            print("Document not set in AppState")
          return
        }
        let newNode = document.addChild(to: parent, ofType: childType)
        self.selectedNode = newNode
    }
    
    func deleteNode(node: FDDNode) {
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
    
    func load() {
       guard let document = document else {
            print("Document not set in AppState")
           return
       }
        self.rootNode = document.appState.rootNode
        self.selectedNode = document.appState.selectedNode
    }
}
