import SwiftUI
import UniformTypeIdentifiers

struct DropViewDelegate: DropDelegate {
    let feature: Feature
    @Binding var draggedFeature: Feature?

    func performDrop(info: DropInfo) -> Bool {
        draggedFeature = nil
        return true
    }

    func dropEntered(info: DropInfo) {
        guard let draggedFeature = draggedFeature,
              let parentFeatures = feature.parentActivity?.features,
              let fromIndex = parentFeatures.firstIndex(where: { $0.id == draggedFeature.id }),
              let toIndex = parentFeatures.firstIndex(where: { $0.id == feature.id })
         else { return }
          guard draggedFeature.id != feature.id else { return }


        withAnimation {
           let temp = parentFeatures[fromIndex]
           feature.parentActivity?.features?.remove(at: fromIndex)
           feature.parentActivity?.features?.insert(temp, at: toIndex)

        }
    }
}
