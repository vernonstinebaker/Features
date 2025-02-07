import Foundation

extension Array {
    func moving(fromOffsets: IndexSet, toOffset: Int) -> [Element] {
        var updated = self
        updated.move(fromOffsets: fromOffsets, toOffset: toOffset)
        return updated
    }
}
