import Foundation
import Combine
import SwiftUI

class UnassignedFeatureManager: ObservableObject {
    @Published private(set) var features: [Feature] = []
    private weak var undoManager: UndoManager?

    init(undoManager: UndoManager?) {
        self.undoManager = undoManager
    }

    func createFeature() {
        let newFeature = Feature(name: "New Feature")
        features.append(newFeature)
        registerUndoForCreate(newFeature: newFeature)
        updateDisplayOrders()
    }

    func deleteFeature(feature: Feature) {
        guard let index = features.firstIndex(of: feature) else { return }
        let deletedFeature = features.remove(at: index)
        registerUndoForDelete(deletedFeature: deletedFeature, index: index)
        updateDisplayOrders()
    }

    func moveFeature(fromOffsets: IndexSet, toOffset: Int) {
        let oldFeatures = features
        features = features.moving(fromOffsets: fromOffsets, toOffset: toOffset)
        registerUndoForMove(oldFeatures: oldFeatures)
        updateDisplayOrders()
    }

    func removeFeature(feature: Feature) {
        guard let index = features.firstIndex(of: feature) else { return }
        let removedFeature = features.remove(at: index)
        registerUndoForRemove(removedFeature: removedFeature, index: index)
        updateDisplayOrders()
    }

    func insertFeature(_ feature: Feature, at index: Int) {
        features.insert(feature, at: index)
        updateDisplayOrders()
        registerUndoForInsert(feature: feature, at: index)
    }

    func setFeatures(newFeatures: [Feature]) {
        features = newFeatures
        updateDisplayOrders()
    }

    private func updateDisplayOrders() {
        for (index, feature) in features.enumerated() {
            feature.displayOrder = index
        }
    }

    private func registerUndoForCreate(newFeature: Feature) {
        undoManager?.registerUndo(withTarget: self) { target in
            target.features.removeAll { $0.id == newFeature.id }
            target.updateDisplayOrders()
        }
    }

    private func registerUndoForDelete(deletedFeature: Feature, index: Int) {
        undoManager?.registerUndo(withTarget: self) { target in
            target.features.insert(deletedFeature, at: index)
            target.updateDisplayOrders()
        }
    }

    private func registerUndoForMove(oldFeatures: [Feature]) {
        undoManager?.registerUndo(withTarget: self) { target in
            target.features = oldFeatures
            target.updateDisplayOrders()
        }
    }

    private func registerUndoForRemove(removedFeature: Feature, index: Int) {
        undoManager?.registerUndo(withTarget: self) { target in
            target.features.insert(removedFeature, at: index)
            target.updateDisplayOrders()
        }
    }

    private func registerUndoForInsert(feature: Feature, at index: Int) {
        undoManager?.registerUndo(withTarget: self) { target in
            target.features.remove(at: index)
            target.updateDisplayOrders()
        }
    }
}
