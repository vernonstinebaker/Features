import SwiftUI

struct BreadcrumbView: View {
    @Binding var path: [FDDNode] // Use Binding to make it reactive
    @Binding var selectedNode: FDDNode?

    var body: some View {
        VStack(spacing: 0) {
            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 8) {
                    ForEach(path) { node in
                        if path.first?.id != node.id {
                            Image(systemName: "chevron.right")
                                .foregroundStyle(.secondary)
                                .imageScale(.small)
                        }
                        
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
}
