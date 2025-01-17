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
                        self.selectedNode = parent // Shift focus to the parent
                    } else if document.rootNode?.id == selectedNode.id {
                        document.rootNode = nil
                        self.selectedNode = nil // If the root node is deleted, clear the selection
                    }
                }
            })
        }
    }
}

extension View {
    func confirmDelete(isPresented: Binding<Bool>, onConfirm: @escaping () -> Void) -> some View {
        self.confirmationDialog("Delete Node", isPresented: isPresented, actions: {
            Button("Delete", role: .destructive, action: onConfirm)
            Button("Cancel", role: .cancel) {}
        }, message: {
            Text("Are you sure you want to delete this node and all its children? This action cannot be undone.")
        })
    }
}
