import SwiftUI

struct FeatureListView: View {
    @ObservedObject var project: Project
    private let visibleRows = 6
    
    var body: some View {
        VStack(spacing: 0) {
            headerView
            columnHeaders
            featureList
        }
    }
    
    // Header View
    private var headerView: some View {
        HStack {
            Text("Features")
                .font(.headline)
            Spacer()
            Button(action: addFeature) {
                HStack {
                    Image(systemName: "plus.circle.fill")
                        .foregroundColor(.accentColor)
                    Text("New Feature")
                        .foregroundColor(.accentColor)
                }
            }
        }
        .padding(.bottom, 8)
    }
    
    // Column Headers
    private var columnHeaders: some View {
        HStack {
            Text("Name")
                .font(.subheadline)
                .foregroundStyle(.secondary)
                .frame(maxWidth: .infinity, alignment: .leading)
            Text("Status")
                .font(.subheadline)
                .foregroundStyle(.secondary)
                .frame(width: 100)
            Text("")
                .frame(width: 30)
        }
        .padding(.horizontal, 8)
        .padding(.vertical, 6)
        .background(Color(.separatorColor).opacity(0.1))
    }
    
    // Feature List
    private var featureList: some View {
        ScrollView {
            VStack(spacing: 0) {
                ForEach(0..<max(visibleRows, project.features?.count ?? 0), id: \.self) { index in
                    if let features = project.features, index < features.count {
                        // Safely create a non-optional Binding<Feature>
                        let featureBinding = Binding<Feature>(
                            get: { features[index] },
                            set: { project.features?[index] = $0 }
                        )
                        FeatureRow(feature: featureBinding, onDelete: {
                            project.deleteFeature(at: index)
                        })
                    } else {
                        EmptyFeatureRow()
                    }
                }
            }
        }
        .frame(height: CGFloat(visibleRows) * 32)
        .background(RoundedRectangle(cornerRadius: 8)
            .stroke(Color(.separatorColor), lineWidth: 1))
    }
    
    // Add Feature
    private func addFeature() {
        let newFeature = Feature(
            name: "New Feature",
            seq: (project.features?.count ?? 0) + 1,
            displayOrder: project.features?.count ?? 0
        )
        project.addFeature(newFeature)
    }
}
