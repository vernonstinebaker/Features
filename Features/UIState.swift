import Foundation
import SwiftUI
import Combine

class UIState: ObservableObject {
    enum ParkingLotPackingMode: String, CaseIterable, Identifiable {
        case stableGapFill // Original gap-fill strategy preserving order mostly
        case fullReorder   // Global reorder by size
        case denseFill     // Aggressive gap fill + intra-shelf expansion
        case optimal       // Advanced bin packing with optimal rectangle arrangement
        var id: String { rawValue }
        var label: String {
            switch self {
            case .stableGapFill: return "Gap Fill"
            case .fullReorder: return "Full Reorder"
            case .denseFill: return "Dense Fill"
            case .optimal: return "Optimal"
            }
        }
    }
    // Zoom / Pan state for the parking-lot chart
    @Published var parkingLotScale: CGFloat = 1.0
    @Published var parkingLotOffset: CGSize = .zero
    @Published var isParkingLotFitActive: Bool = false
    @Published var isParkingLotZoomEnabled: Bool = false
    @Published var parkingLotPackingMode: ParkingLotPackingMode = .stableGapFill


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
