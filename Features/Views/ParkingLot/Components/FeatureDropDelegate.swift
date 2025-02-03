import SwiftUI
import UniformTypeIdentifiers

struct FeatureDropDelegate: DropDelegate {
    let feature: Feature
    @Binding var draggedFeature: Feature?
    @Binding var items: [Feature]?
    var getUndoManager: (() -> UndoManager?)?
    
    init(feature: Feature, draggedFeature: Binding<Feature?>, items: Binding<[Feature]?>, getUndoManager: (() -> UndoManager?)? = nil) {
        self.feature = feature
        self._draggedFeature = draggedFeature
        self._items = items
        self.getUndoManager = getUndoManager
    }
    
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
        
        let oldFeatures = features
        
        withAnimation {
            features.move(fromOffsets: IndexSet(integer: fromIndex),
                       toOffset: toIndex > fromIndex ? toIndex + 1 : toIndex)
            
            for (index, feature) in features.enumerated() {
                feature.displayOrder = index
            }
            
            activity.features = features
            activity.objectWillChange.send()
            
            var currentNode: FDDNode? = activity
            while let node = currentNode {
                node.objectWillChange.send()
                currentNode = node.parent
            }
            
            items = features
        }
        
        if let undoManager = getUndoManager?() {
            undoManager.registerUndo(withTarget: activity) { target in
                target.features = oldFeatures
                target.renumberFeatures()
                target.objectWillChange.send()
                
                var currentNode: FDDNode? = target
                while let node = currentNode {
                    node.objectWillChange.send()
                    currentNode = node.parent
                }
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
