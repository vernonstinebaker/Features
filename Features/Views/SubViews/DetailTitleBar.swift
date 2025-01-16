import SwiftUI

struct DetailTitleBar: View {
    @ObservedObject var node: FDDNode // Use @ObservedObject to observe changes

    var body: some View {
        HStack {
            // Node type icon or label
            Text(node.type.rawValue)
                .font(.headline)
                .foregroundColor(.secondary)
                .padding(.horizontal, 8)
                .padding(.vertical, 4)
                .background(Color(.controlBackgroundColor)) // macOS-compatible background color
                .cornerRadius(4)

            // Node name
            Text(node.name) // This will now update when node.name changes
                .font(.title2)
                .fontWeight(.medium)
                .lineLimit(1)

            Spacer()
        }
        .padding(.horizontal)
        .padding(.vertical, 8)
        .background(Color(.windowBackgroundColor)) // macOS-compatible background color
        .overlay(
            Rectangle()
                .frame(height: 1)
                .foregroundColor(Color(.separatorColor)), // macOS-compatible separator color
            alignment: .bottom
        )
    }
}
