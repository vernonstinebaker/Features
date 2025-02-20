import SwiftUI

struct BreadcrumbNodeView: View {
    @ObservedObject var node: FDDNode
    @EnvironmentObject var uiState: UIState

    var body: some View {
        Button(action: {
            uiState.selectNode(node)
        }) {
            Text(node.name)
                .lineLimit(1)
                .padding(.vertical, 4)
                .padding(.horizontal, 8)
                .background(uiState.selectedNode?.id == node.id ? Color.blue.opacity(0.2) : Color.clear)
                .cornerRadius(4)
        }
        .buttonStyle(.plain)
    }
}
