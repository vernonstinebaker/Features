import SwiftUI

struct TreeNodeView: View {
    @ObservedObject var node: FDDNode
    @Binding var selectedNode: FDDNode?
    @ObservedObject var document: FeaturesDocument
    let level: Int
    @State private var isExpanded: Bool = true
    @State private var showDeleteConfirmation: Bool = false

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            // Node row
            HStack(spacing: 8) {
                // Expand/collapse button
                if !node.children.isEmpty {
                    Image(systemName: isExpanded ? "chevron.down" : "chevron.right")
                        .font(.caption)
                        .onTapGesture {
                            withAnimation {
                                isExpanded.toggle()
                            }
                        }
                } else {
                    Image(systemName: "chevron.right")
                        .font(.caption)
                        .foregroundColor(.clear)
                }

                // Node name
                Text(node.name)
                    .foregroundStyle(.primary)
                    .frame(minWidth: 150, alignment: .leading)

                Spacer()

                // Node type and progress
                HStack(spacing: 16) {
                    Text(node.type.rawValue)
                        .foregroundStyle(.primary)
                        .font(.caption)
                        .frame(width: 100, alignment: .trailing)

                    // Progress display (only for nodes that have progress)
                    if let progress = progress(for: node), progress.total > 0 {
                        let percentage = Int((Double(progress.completed) / Double(progress.total)) * 100)
                        Text("\(percentage)%")
                            .foregroundStyle(.secondary)
                            .frame(width: 50, alignment: .trailing)
                    } else {
                        // Fallback for nodes without progress or invalid progress
                        Text("0%")
                            .foregroundStyle(.secondary)
                            .frame(width: 50, alignment: .trailing)
                    }
                }
            }
            .frame(height: 24)
            .contentShape(Rectangle())
            .onTapGesture {
                selectedNode = node
            }
            .padding(.leading, CGFloat(level * 20))
            .padding(.trailing, 8)
            .background(selectedNode?.id == node.id ? Color.accentColor.opacity(0.1) : Color.clear)
            .contextMenu {
                // Add Child Nodes
                ForEach(node.allowedChildTypes, id: \.self) { childType in
                    Button("Add \(childType.rawValue)") {
                        let newNode = document.addChild(to: node, ofType: childType)
                        selectedNode = newNode // Set focus to the new node
                    }
                }

                // Delete Node (with confirmation)
                Button(role: .destructive) {
                    showDeleteConfirmation = true
                } label: {
                    Label("Delete", systemImage: "trash")
                }
            }
            .alert("Delete Node", isPresented: $showDeleteConfirmation) {
                Button("Delete", role: .destructive) {
                    deleteNode()
                }
                Button("Cancel", role: .cancel) {}
            } message: {
                Text("Are you sure you want to delete this node and all its children? This action cannot be undone.")
            }

            // Children (if expanded)
            if isExpanded {
                ForEach(node.children) { child in
                    TreeNodeView(
                        node: child,
                        selectedNode: $selectedNode,
                        document: document,
                        level: level + 1
                    )
                }
            }
        }
    }

    // Helper function to get progress for a node
    private func progress(for node: FDDNode) -> Progress? {
        switch node {
        case let feature as Feature:
            return feature.progress
        case let aspect as Aspect:
            return aspect.progress
        case let subject as Subject:
            return subject.progress
        case let activity as Activity:
            return activity.progress
        default:
            return nil
        }
    }

    // Helper function to delete the node and its children
    private func deleteNode() {
        if let parent = node.parent {
            parent.removeChild(node)
        } else if document.rootNode.id == node.id {
            // Handle the case where the root node is being deleted
            document.rootNode = Program(name: "Root Program") // Reset to a new root node
        }
    }
}
