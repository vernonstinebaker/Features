import SwiftUI

struct TreeNodeView: View {
    @ObservedObject var node: FDDNode
    @EnvironmentObject var appState: AppState
    @ObservedObject var document: FeaturesDocument
    let level: Int
    @State private var isExpanded: Bool = true
    @State private var showDeleteConfirmation: Bool = false

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            HStack(spacing: 8) {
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

                Text(node.name)
                    .foregroundStyle(.primary)
                    .frame(minWidth: 150, alignment: .leading)

                Spacer()

                HStack(spacing: 16) {
                    Text(node.type.rawValue)
                        .foregroundStyle(.primary)
                        .font(.caption)
                        .frame(width: 100, alignment: .trailing)

                    if let progress = node.calculateProgress(), progress.total > 0 {
                        let percentage = Int((Double(progress.completed) / Double(progress.total)) * 100)
                        Text("\(percentage)%")
                            .foregroundStyle(.secondary)
                            .frame(width: 50, alignment: .trailing)
                    } else {
                        Text("0%")
                            .foregroundStyle(.secondary)
                            .frame(width: 50, alignment: .trailing)
                    }
                }
            }
            .frame(height: 24)
            .contentShape(Rectangle())
            .onTapGesture {
                appState.selectNode(node: node)
            }
            .padding(.leading, CGFloat(level * 20))
            .padding(.trailing, 8)
            .background(appState.selectedNode?.id == node.id ? Color.accentColor.opacity(0.1) : Color.clear)
            .contextMenu {
                ForEach(node.allowedChildTypes, id: \.self) { childType in
                    Button("Add \(childType.rawValue)") {
                        appState.addChild(to: node, ofType: childType, document: document)
                    }
                }

                Button(role: .destructive) {
                    showDeleteConfirmation = true
                } label: {
                    Label("Delete", systemImage: "trash")
                }
            }
            .confirmDelete(isPresented: $showDeleteConfirmation) {
                appState.deleteNode(node: node, document: document)
            }

            if isExpanded {
               ForEach(node.children) { child in
                    TreeNodeView(
                        node: child,
                        document: document,
                        level: level + 1
                    )
                }
            }
        }
        .onReceive(node.objectWillChange) { _ in
            print("Received notice to update view for node \(node.name)")
        }
    }
}
