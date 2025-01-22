import SwiftUI

struct BreadcrumbNodeView: View {
    @ObservedObject var node: FDDNode
    @EnvironmentObject var appState: AppState

    var body: some View {
        Button(action: {
            appState.selectNode(node: node)
        }) {
            Text(node.name)
                .lineLimit(1)
                .padding(.vertical, 4)
                .padding(.horizontal, 8)
                .background(appState.selectedNode?.id == node.id ? Color.blue.opacity(0.2) : Color.clear)
                .cornerRadius(4)
        }
        .buttonStyle(.plain)
    }
}
