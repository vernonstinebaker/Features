import Foundation
import Combine
import SwiftUI

@propertyWrapper
public class UndoablePublished<Value>: ObservableObject {
    @Published private var value: Value
    
    public var wrappedValue: Value {
        get { value }
        set {
            objectWillChange.send()
            guard let undoManager = undoManager else {
                value = newValue
                return
            }
            let oldValue = value
            undoManager.registerUndo(withTarget: self) { target in
                target.wrappedValue = oldValue
            }
            value = newValue
        }
    }
    
    public weak var undoManager: UndoManager?
    
    public init(wrappedValue: Value, undoManager: UndoManager? = nil) {
        self.value = wrappedValue
        self.undoManager = undoManager
    }
    
    public var projectedValue: Published<Value>.Publisher {
        _value.projectedValue
    }
}

extension UndoablePublished where Value: ExpressibleByNilLiteral {
    public convenience init(undoManager: UndoManager? = nil) {
        self.init(wrappedValue: nil, undoManager: undoManager)
    }
}
