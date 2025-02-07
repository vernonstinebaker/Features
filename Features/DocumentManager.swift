import Foundation

class DocumentManager {
    private weak var document: FeaturesDocument?

    init(document: FeaturesDocument) {
        self.document = document
    }

    func createRootNode(rootNodeType: NodeType) {
        document?.createRootNode(rootNodeType: rootNodeType)
    }

    func addChild(to parent: FDDNode, ofType childType: NodeType, appState: AppState) {
        document?.addChild(to: parent, ofType: childType, appState: appState)
    }

    func deleteNode(node: FDDNode, appState: AppState) {
        document?.deleteNode(node: node, appState: appState)
    }

    func loadAppState() {
        document?.loadAppState()
    }
}
