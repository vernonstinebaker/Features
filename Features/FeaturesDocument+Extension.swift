import Foundation
import UniformTypeIdentifiers
import AppKit

extension FeaturesDocument {
    func addChild(to parent: FDDNode, ofType childType: NodeType) -> FDDNode {
        let newNode = nodeFactory.createNode(ofType: childType, parent: parent)
        
        undoManager?.registerUndo(withTarget: self) { target in
            parent.removeChild(newNode)
            target.appState.selectedNode = parent
        }
        
        parent.addChild(newNode)
        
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
