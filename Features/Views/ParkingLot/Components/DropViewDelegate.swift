import SwiftUI

struct DropViewDelegate: DropDelegate {
    let feature: Feature
    @Binding var draggedFeature: Feature?
    
    func performDrop(info: DropInfo) -> Bool {
        guard let draggedFeature = draggedFeature,
              let sourceActivity = draggedFeature.parentActivity,
              let targetActivity = feature.parentActivity else {
            return false
        }
        
        // Get indices for reordering
        guard let fromIndex = sourceActivity.features?.firstIndex(where: { $0.id == draggedFeature.id }),
              let toIndex = targetActivity.features?.firstIndex(where: { $0.id == feature.id }) else {
            return false
        }
        
        // If same activity, reorder
        if sourceActivity.id == targetActivity.id {
            withAnimation {
                sourceActivity.features?.move(fromOffsets: IndexSet(integer: fromIndex),
                                           toOffset: toIndex > fromIndex ? toIndex + 1 : toIndex)
            }
        }
        
        self.draggedFeature = nil
        return true
    }
    
    func dropEntered(info: DropInfo) {
        guard let draggedFeature = draggedFeature,
              draggedFeature.id != feature.id,
              let sourceActivity = draggedFeature.parentActivity,
              let targetActivity = feature.parentActivity,
              sourceActivity.id == targetActivity.id else {
            return
        }
        
        // Only allow reordering within same activity
        withAnimation(.easeInOut(duration: 0.3)) {
            let fromIndex = sourceActivity.features?.firstIndex(where: { $0.id == draggedFeature.id }) ?? 0
            let toIndex = targetActivity.features?.firstIndex(where: { $0.id == feature.id }) ?? 0
            
            if fromIndex != toIndex {
                sourceActivity.features?.move(fromOffsets: IndexSet(integer: fromIndex),
                                           toOffset: toIndex > fromIndex ? toIndex + 1 : toIndex)
            }
        }
    }
    
    func dropUpdated(info: DropInfo) -> DropProposal? {
        return DropProposal(operation: .move)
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
