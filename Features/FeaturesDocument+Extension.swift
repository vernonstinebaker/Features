import Foundation
import SwiftUI
import UniformTypeIdentifiers

extension FeaturesDocument {
    func addChild(to parent: FDDNode, ofType childType: NodeType) -> FDDNode {
        let newNode = nodeFactory.createNode(ofType: childType, parent: parent)
        
        undoManager?.registerUndo(withTarget: self) { target in
            parent.removeChild(newNode)
            target.rootNode = target.rootNode // Trigger update if needed
        }
        
        parent.addChild(newNode)
        objectWillChange.send()
        
        return newNode
    }
    
    func save(_ sender: Any?) throws {
        NSDocumentController.shared.currentDocument?.save(sender)
        DocumentDirtyTracker.shared.reset()
    }
}

extension UTType {
    static var featuresDocument: UTType { UTType(exportedAs: "plus.agility.features") }
}
