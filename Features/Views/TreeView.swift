import SwiftUI

struct TreeView: View {
    @ObservedObject var node: FDDNode
    @Binding var selectedNode: FDDNode?
    @ObservedObject var document: FeaturesDocument

    var body: some View {
        VStack(spacing: 0) {
            ScrollView {
                VStack(alignment: .leading, spacing: 0) {
                    TreeNodeView(
                        node: node,
                        selectedNode: $selectedNode,
                        document: document,
                        level: 0
                    )
                }
                .padding(.leading, 8)
            }

            // Add the toolbar at the bottom
            TreeViewToolbar(selectedNode: selectedNode, onAdd: {
                if let selectedNode = selectedNode, !selectedNode.allowedChildTypes.isEmpty {
                    let childType = selectedNode.allowedChildTypes[0]
                    let newNode = document.addChild(to: selectedNode, ofType: childType)
                    self.selectedNode = newNode
                }
            }, onDelete: {
                if let selectedNode = selectedNode {
                    if let parent = selectedNode.parent {
                        parent.removeChild(selectedNode)
                    } else if document.rootNode.id == selectedNode.id {
                        document.rootNode = Program(name: "Root Program")
                    }
                    self.selectedNode = nil
                }
            })
            .padding(.horizontal, 8)
        }
    }
}

