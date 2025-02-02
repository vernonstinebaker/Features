import Foundation
import SwiftUI
import Combine

@propertyWrapper
public class UndoablePublished<Value>: ObservableObject {
    @Published private var value: Value

    public var wrappedValue: Value {
        get { value }
        set {
            objectWillChange.send()
             guard let undoManager = UndoManagerSingleton.shared.undoManager else {
                value = newValue
                return
            }
            let oldValue = value
            undoManager.registerUndo(withTarget: self) { target in
                target.wrappedValue = oldValue
            }
            value = newValue
            DocumentDirtyTracker.shared.setDirty()
        }
    }
    
    public init(wrappedValue: Value) {
        self.value = wrappedValue
    }

    public var projectedValue: Published<Value>.Publisher {
        _value.projectedValue
    }
}

extension UndoablePublished where Value: ExpressibleByNilLiteral {
    public convenience init() {
        self.init(wrappedValue: nil)
    }
}
