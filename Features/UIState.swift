import Foundation
import SwiftUI
import Combine

class UIState: ObservableObject {
    @Published var selectedNode: FDDNode?
    @Published var selectedTab: Int = 0
    var selectedNodeId: UUID?
    private var cancellables = Set<AnyCancellable>()

    func selectNode(_ node: FDDNode?) {
        selectedNodeId = node?.id
        selectedNode = node
    }

    func setTab(_ tab: Int) {
        selectedTab = tab
    }

    func updateSelectedNode(rootNode: FDDNode?) {
        if let rootNode = rootNode, let selectedNodeId = selectedNodeId {
            selectedNode = findNode(with: selectedNodeId, in: rootNode)
        } else {
            selectedNode = nil
        }
    }

    private func findNode(with id: UUID, in node: FDDNode) -> FDDNode? {
        if node.id == id { return node }
        for child in node.children {
            if let found = findNode(with: id, in: child) { return found }
        }
        return nil
    }

    func setupSubscriber(document: FeaturesDocument) {
        document.$rootNode
            .receive(on: DispatchQueue.main)
            .sink { [weak self] rootNode in
                self?.updateSelectedNode(rootNode: rootNode)
            }
            .store(in: &cancellables)

        document.unassignedFeatureManager.$features
            .receive(on: DispatchQueue.main)
            .sink { [weak self] _ in
                self?.objectWillChange.send()
            }
            .store(in: &cancellables)
    }
}
