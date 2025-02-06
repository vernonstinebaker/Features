import SwiftUI
import UniformTypeIdentifiers

struct FeatureDropDelegate: DropDelegate {
    let feature: Feature
    @Binding var draggedFeature: Feature?
    @Binding var items: [Feature]?
    var getUndoManager: (() -> UndoManager?)?
    
    func performDrop(info: DropInfo) -> Bool {
        draggedFeature = nil
        return true
    }
    
    func dropEntered(info: DropInfo) {
        guard let draggedFeature = draggedFeature,
              let activity = feature.parentActivity,
              let features = items,
              let fromIndex = features.firstIndex(where: { $0.id == draggedFeature.id }),
              let toIndex = features.firstIndex(where: { $0.id == feature.id }),
              fromIndex != toIndex else { return }
        
        var newFeatures = features
        let oldFeatures = features
        
        let movedFeature = newFeatures.remove(at: fromIndex)
        
        let insertionIndex = toIndex > fromIndex ? toIndex : toIndex
        newFeatures.insert(movedFeature, at: insertionIndex)
        
        for (index, feature) in newFeatures.enumerated() {
            feature.displayOrder = index
        }
        
        activity.features = newFeatures
        items = newFeatures
        
        activity.objectWillChange.send()
        feature.parent?.objectWillChange.send()
        
        if let undoManager = getUndoManager?() {
            undoManager.registerUndo(withTarget: activity) { target in
                target.features = oldFeatures
                target.renumberFeatures()
                target.objectWillChange.send()
                target.parent?.objectWillChange.send()
                
                self.items = oldFeatures
            }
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
