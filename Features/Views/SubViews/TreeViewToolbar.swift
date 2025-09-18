import SwiftUI

struct TreeViewToolbar: View {
    let selectedNode: FDDNode?
    let onAdd: () -> Void
    let onDelete: () -> Void
    @EnvironmentObject var uiState: UIState
    @EnvironmentObject var document: FeaturesDocument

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
                    onDelete()
                }
            }) {
                Image(systemName: "minus.square")
                    .font(.system(size: 16))
                    .foregroundStyle(selectedNode == nil ? .gray : .red)
            }
            .buttonStyle(.plain)
            .disabled(selectedNode == nil)
        }
        .frame(maxWidth: .infinity)
        .frame(height: 36)
        .background(Color.platformWindowBackground)
        .overlay(
            Rectangle()
                .frame(height: 1)
                .foregroundColor(Color.platformSeparatorColor.opacity(0.3)),
            alignment: .top
        )
    }
}
