import SwiftUI

struct TreeView: View {
    @ObservedObject var node: FDDNode
    @EnvironmentObject var appState: AppState
    @ObservedObject var document: FeaturesDocument
    
    var body: some View {
        VStack(spacing: 0) {
            ScrollView {
                VStack(alignment: .leading, spacing: 0) {
                    TreeNodeView(
                        document: document,
                        level: 0,
                        node: node
                    )
                }
                .padding(.leading, 8)
            }

            // Add the toolbar at the bottom
            TreeViewToolbar(selectedNode: appState.selectedNode, onAdd: {
                if let selectedNode = appState.selectedNode, !selectedNode.allowedChildTypes.isEmpty {
                    let childType = selectedNode.allowedChildTypes[0]
                    appState.addChild(to: selectedNode, ofType: childType)
                }
            }, onDelete: {
                if let selectedNode = appState.selectedNode {
                    appState.deleteNode(node: selectedNode)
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
