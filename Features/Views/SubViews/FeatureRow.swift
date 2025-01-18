import SwiftUI

struct FeatureRow: View {
    @Binding var feature: Feature

    var body: some View {
        HStack {
            // Drag handle
            Image(systemName: "line.3.horizontal")
                .foregroundColor(.gray)
                .frame(width: 20)
                .padding(.trailing, 4)

            // Name field
            TextField("Name", text: $feature.name)
                .textFieldStyle(.plain)
                .frame(maxWidth: .infinity, alignment: .leading)

            // Initials field
            TextField("", text: Binding(
                get: { feature.initials ?? "" },
                set: { feature.initials = $0.isEmpty ? nil : $0 }
            ))
            .textFieldStyle(.plain)
            .frame(width: 80)
        }
    }
}
