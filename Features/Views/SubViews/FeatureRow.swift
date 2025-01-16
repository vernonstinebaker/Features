import SwiftUI

struct FeatureRow: View {
    @Binding var feature: Feature
    let onDelete: () -> Void
    
    var body: some View {
        HStack {
            // TextField for editing the feature name
            TextField("Name", text: $feature.name)
                .textFieldStyle(.plain)
                .frame(maxWidth: .infinity, alignment: .leading)
            
            // Display the feature status
            Text(feature.status.rawValue)
                .frame(width: 100)
            
            // Delete button
            Button(action: onDelete) {
                Image(systemName: "minus.circle.fill")
                    .foregroundColor(.red)
            }
            .buttonStyle(.plain)
            .frame(width: 30)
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

struct EmptyFeatureRow: View {
    var body: some View {
        HStack {
            Text("")
                .frame(maxWidth: .infinity, alignment: .leading)
            Text("")
                .frame(width: 100)
            Text("")
                .frame(width: 30)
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
