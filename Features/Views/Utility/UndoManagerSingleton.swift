import Foundation

class UndoManagerSingleton {
    static let shared = UndoManagerSingleton()
    
    private var _undoManager: UndoManager?

    var undoManager: UndoManager? {
        get {
            return _undoManager
        }
        set {
            _undoManager = newValue
        }
    }

    private init() {} // Prevent instantiation

    func setUndoManager(_ manager: UndoManager?) {
        self.undoManager = manager
    }
}
