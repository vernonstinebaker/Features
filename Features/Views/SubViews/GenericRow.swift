import SwiftUI

struct GenericRow<Content: View>: View {
    let content: () -> Content
    var onDelete: (() -> Void)? = nil

    init(@ViewBuilder content: @escaping () -> Content, onDelete: (() -> Void)? = nil) {
            self.content = content
            self.onDelete = onDelete
        }
    
    var body: some View {
            HStack {
                content()

                if let onDelete = onDelete {
                    Button(action: onDelete) {
                        Image(systemName: "minus.circle.fill")
                            .foregroundColor(.red)
                    }
                    .buttonStyle(.plain)
                    .frame(width: 30)
                } else {
                    Spacer().frame(width: 30)
                }
            }
            .padding(.horizontal, 8)
            .padding(.vertical, 6)
            .background(Color(.textBackgroundColor))
            .overlay(
                Rectangle()
                    .frame(height: 1)
                    .foregroundColor(Color(.separatorColor))
                    .opacity(0.3),
                alignment: .bottom
            )
        }
}
