import Foundation
import Combine

class DocumentDirtyTracker: ObservableObject {
    static let shared = DocumentDirtyTracker()
    @Published var isDirty: Bool = false
    
    private init() {} // Prevent external instantiation

    func setDirty() {
       isDirty = true
    }
    
    func reset() {
        isDirty = false
    }
}
