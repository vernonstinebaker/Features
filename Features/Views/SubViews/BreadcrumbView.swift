import SwiftUI

struct BreadcrumbView: View {
    @Binding var selectedNode: FDDNode?
    @EnvironmentObject var document: FeaturesDocument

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
                        BreadcrumbNodeView(node: node, selectedNode: $selectedNode)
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
        guard let selectedNode = selectedNode else {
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

// A subview to observe changes to the node's name
struct BreadcrumbNodeView: View {
    @ObservedObject var node: FDDNode
    @Binding var selectedNode: FDDNode?

    var body: some View {
        Button(action: {
            selectedNode = node
        }) {
            Text(node.name)
                .lineLimit(1)
                .padding(.vertical, 4)
                .padding(.horizontal, 8)
                .background(selectedNode?.id == node.id ? Color.blue.opacity(0.2) : Color.clear)
                .cornerRadius(4)
        }
        .buttonStyle(.plain)
    }
}
