import Foundation

protocol FDDNodeFactory {
    func createNode(ofType type: NodeType, parent: FDDNode?) -> FDDNode
}
