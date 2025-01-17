import SwiftUI

struct FeatureRow: View {
    @Binding var feature: Feature
    
    var body: some View {
        HStack {
            // TextField for editing the feature name
            TextField("Name", text: $feature.name)
                .textFieldStyle(.plain)
                .frame(maxWidth: .infinity, alignment: .leading)
            
            // Display the feature status
            Text(feature.status.rawValue)
                .frame(width: 100)
        }
    }
}
