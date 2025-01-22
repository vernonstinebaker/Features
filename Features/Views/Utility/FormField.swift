import SwiftUI

struct FormField: View {
    let title: String
    @Binding var text: String
    var isOptional: Bool = false

    var body: some View {
        VStack(alignment: .leading) {
            TextField(title, text: $text)
                .textFieldStyle(.roundedBorder)
                .overlay(alignment: .trailing) {
                    if isOptional && text.isEmpty {
                        Text("optional")
                            .font(.caption)
                            .foregroundStyle(.secondary)
                            .padding(.trailing, 8)
                    }
                }
        }
    }
}
