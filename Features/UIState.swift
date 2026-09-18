import Foundation
import SwiftUI
import Combine

class UIState: ObservableObject {
    // Zoom / Pan state for the parking-lot chart
    @Published var parkingLotScale: CGFloat = 1.0
    @Published var parkingLotOffset: CGSize = .zero
    @Published var isParkingLotFitActive: Bool = false
    @Published var isParkingLotZoomEnabled: Bool = false
    
    // Zoom / Pan state specifically for the fit-to-canvas view
    @Published var fitCanvasScale: CGFloat = 1.0
    @Published var fitCanvasOffset: CGSize = .zero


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
