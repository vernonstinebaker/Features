import SwiftUI
import Combine

struct TreeNodeView: View {
    @EnvironmentObject var uiState: UIState
    @ObservedObject var document: FeaturesDocument
    let level: Int
    @State private var isExpanded: Bool = true
    
    @ObservedObject var node: FDDNode
    
    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            HStack(spacing: 8) {
                if !node.children.isEmpty {
                    Image(systemName: isExpanded ? "chevron.down" : "chevron.right")
                        .accessibilityIdentifier("chevron-\(node.id.uuidString)")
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
                    .accessibilityIdentifier("TreeNode-\(node.id.uuidString)")
                Spacer()
                
                HStack(spacing: 16) {
                    Text(node.type.rawValue)
                        .foregroundStyle(.primary)
                        .font(.caption)
                        .frame(width: 100, alignment: .trailing)
                    
                    Text(percentageText)
                        .foregroundStyle(.secondary)
                        .frame(width: 50, alignment: .trailing)
                        .accessibilityIdentifier("TreeNodePercentage-\(node.id.uuidString)")
                }
            }
            .frame(height: 24)
            .contentShape(Rectangle())
            .onTapGesture {
                uiState.selectNode(node)
            }
            .accessibilityIdentifier(level == 0 ? "RootNodeTap" : "TreeNodeTap-\(node.id.uuidString)")
            .padding(.leading, CGFloat(level * 20))
            .padding(.trailing, 8)
            .background(uiState.selectedNode?.id == node.id ? Color.accentColor.opacity(0.1) : Color.clear)
            .contextMenu {
                ForEach(node.allowedChildTypes, id: \.self) { childType in
                    Button("Add \(childType.rawValue)") {
                        let newNode = document.addChild(to: node, ofType: childType)
                        uiState.selectNode(newNode)
                    }
                }
                
                Button(role: .destructive) {
                    document.deleteNode(node: node)
                    uiState.selectNode(node.parent ?? document.rootNode)
                } label: {
                    Label("Delete", systemImage: "trash")
                }
            }
            
            if isExpanded {
                ForEach(node.children) { child in
                    TreeNodeView(
                        document: document,
                        level: level + 1,
                        node: child
                    )
                }
            }
        }
    }
    
    private var percentageText: String {
        guard let progress = node.progress, let milestones = progress.milestones, !milestones.isEmpty else {
            return "0%"
        }
            
        let totalEffort = milestones.reduce(0) { $0 + ($1.definition?.effort ?? 0) }
            
        guard totalEffort > 0 else {
            return "0%"
        }
        
        let percentage = Int((Double(progress.completed) / Double(totalEffort)) * 100)
        return "\(percentage)%"
    }
}
