import SwiftUI

struct TreeNodeView: View {
    @ObservedObject var node: FDDNode
    @Binding var selectedNode: FDDNode?
    @ObservedObject var document: FeaturesDocument
    var indentLevel: Int = 0

    var body: some View {
        VStack(alignment: .leading, spacing: 4) {
            // Node row
            HStack {
                // Indentation
                ForEach(0..<indentLevel, id: \.self) { _ in
                    Rectangle()
                        .fill(Color.gray.opacity(0.3))
                        .frame(width: 8, height: 1)
                }

                // Expand/collapse button
                if !node.children.isEmpty {
                    Button(action: {
                        withAnimation {
                            node.isExpanded.toggle()
                        }
                    }) {
                        Image(systemName: node.isExpanded ? "chevron.down" : "chevron.right")
                            .foregroundColor(.gray)
                            .frame(width: 20, height: 20)
                            .accessibilityLabel(node.isExpanded ? "Collapse" : "Expand")
                    }
                    .buttonStyle(PlainButtonStyle())
                } else {
                    // Placeholder for alignment
                    Rectangle()
                        .fill(Color.clear)
                        .frame(width: 20, height: 20)
                }

                // Node name
                Text(node.name)
                    .onTapGesture {
                        selectedNode = node
                    }
                    .padding(4)
                    .background(selectedNode == node ? Color.blue.opacity(0.2) : Color.clear)
                    .cornerRadius(4)
            }
            .contextMenu {
                ForEach(node.allowedChildTypes, id: \.self) { childType in
                    Button("Add \(childType.rawValue)") {
                        document.addChild(to: node, ofType: childType)
                        selectedNode = node // Set the active node
                    }
                }
            }

            // Children (if expanded)
            if node.isExpanded {
                LazyVStack(alignment: .leading, spacing: 4) {
                    ForEach(node.children) { child in
                        TreeNodeView(node: child, selectedNode: $selectedNode, document: document, indentLevel: indentLevel + 1)
                    }
                }
            }
        }
    }
}
