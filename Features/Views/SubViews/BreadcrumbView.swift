import SwiftUI

struct BreadcrumbView: View {
    @EnvironmentObject var appState: AppState

    var body: some View {
        VStack(spacing: 0) {
            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 8) {
                    ForEach(path, id: \.id) { node in
                        if path.first?.id != node.id {
                            Image(systemName: "chevron.right")
                                .foregroundStyle(.secondary)
                                .imageScale(.small)
                        }

                        // Use an ObservedObject wrapper to observe changes to the node
                        BreadcrumbNodeView(node: node)
                    }
                }
                .padding(.horizontal)
            }
            .frame(height: 36)
            .background(Color(.gray).opacity(0.1))
            .overlay(
                Rectangle()
                    .frame(height: 1)
                    .foregroundColor(Color.gray.opacity(0.3)),
                alignment: .top
            )
        }
    }

    private var path: [FDDNode] {
        guard let selectedNode = appState.selectedNode else {
            return []
        }

        var path: [FDDNode] = []
        var currentNode: FDDNode? = selectedNode
        while let current = currentNode {
            path.insert(current, at: 0)
            currentNode = current.parent
        }
        return path
    }
}
