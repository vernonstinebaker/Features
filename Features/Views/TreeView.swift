import SwiftUI

struct TreeView: View {
    @ObservedObject var node: FDDNode
    @EnvironmentObject var uiState: UIState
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
                .background(
                    GeometryReader { geometry in
                        Color.clear
                            .preference(key: SizePreferenceKey.self, value: geometry.size)
                    }
                )
            }

            TreeViewToolbar(selectedNode: uiState.selectedNode, onAdd: {
                if let selectedNode = uiState.selectedNode, !selectedNode.allowedChildTypes.isEmpty {
                    let childType = selectedNode.allowedChildTypes[0]
                    let newNode = document.addChild(to: selectedNode, ofType: childType)
                    uiState.selectNode(newNode)
                }
            }, onDelete: {
                if let selectedNode = uiState.selectedNode {
                    document.deleteNode(node: selectedNode)
                    uiState.selectNode(selectedNode.parent ?? document.rootNode)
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
