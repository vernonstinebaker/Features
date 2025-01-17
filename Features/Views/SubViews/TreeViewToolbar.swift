import SwiftUI

struct TreeViewToolbar: View {
    let selectedNode: FDDNode?
    let onAdd: () -> Void
    let onDelete: () -> Void
    @State private var showDeleteConfirmation: Bool = false

    var body: some View {
        HStack(spacing: 20) {
            Button(action: onAdd) {
                Image(systemName: "plus.square")
                    .font(.system(size: 16))
                    .foregroundStyle(selectedNode?.allowedChildTypes.isEmpty ?? true ? .gray : .green)
            }
            .buttonStyle(.plain)
            .disabled(selectedNode?.allowedChildTypes.isEmpty ?? true)

            Button(action: {
                if selectedNode != nil {
                    showDeleteConfirmation = true
                }
            }) {
                Image(systemName: "minus.square")
                    .font(.system(size: 16))
                    .foregroundStyle(selectedNode == nil ? .gray : .red)
            }
            .buttonStyle(.plain)
            .disabled(selectedNode == nil)
            .confirmDelete(isPresented: $showDeleteConfirmation) {
                onDelete()
            }
        }
        .frame(maxWidth: .infinity)
        .frame(height: 36)
        .background(Color(.windowBackgroundColor))
        .overlay(
            Rectangle()
                .frame(height: 1)
                .foregroundColor(Color(.separatorColor).opacity(0.3)),
            alignment: .top
        )
    }
}
