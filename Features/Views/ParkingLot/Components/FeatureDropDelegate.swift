import SwiftUI
import UniformTypeIdentifiers

struct FeatureDropDelegate: DropDelegate {
    let feature: Feature
    @Binding var draggedFeature: Feature?
    @Binding var items: [Feature]?
    
    func performDrop(info: DropInfo) -> Bool {
        draggedFeature = nil
        return true
    }
    
    func dropEntered(info: DropInfo) {
        guard let draggedFeature = draggedFeature,
              let activity = feature.parentActivity,
              var features = items,
              let fromIndex = features.firstIndex(where: { $0.id == draggedFeature.id }),
              let toIndex = features.firstIndex(where: { $0.id == feature.id }),
              fromIndex != toIndex else { return }
        
        withAnimation {
            features.move(fromOffsets: IndexSet(integer: fromIndex),
                       toOffset: toIndex > fromIndex ? toIndex + 1 : toIndex)
            activity.features = features
            items = features
        }
    }
    
    func dropUpdated(info: DropInfo) -> DropProposal? {
        DropProposal(operation: .move)
    }
    
    func validateDrop(info: DropInfo) -> Bool {
        guard let draggedFeature = draggedFeature,
              let sourceActivity = draggedFeature.parentActivity,
              let targetActivity = feature.parentActivity else {
            return false
        }
        return sourceActivity.id == targetActivity.id
    }
}
