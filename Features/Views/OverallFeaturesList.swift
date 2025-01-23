import SwiftUI

struct OverallFeaturesList: View {
    @ObservedObject var project: Project
    @EnvironmentObject var appState: AppState

    var body: some View {
        VStack(spacing: 0) {
            headerView
            columnHeaders
            featureList
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
        .padding(.horizontal)
    }

    private var headerView: some View {
        HStack {
            Text("Overall Features")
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

    private var columnHeaders: some View {
        HStack {
            Text("Name")
                .font(.subheadline)
                .foregroundStyle(.secondary)
                .frame(maxWidth: .infinity, alignment: .leading)
            Text("Initials")
                .font(.subheadline)
                .foregroundStyle(.secondary)
                .frame(width: 80)
            Text("")
                .frame(width: 30)
        }
        .padding(.horizontal, 8)
        .padding(.vertical, 6)
        .background(Color(.separatorColor).opacity(0.1))
    }

    private var featureList: some View {
        List {
            ForEach(project.features ?? [], id: \.id) { feature in
                FeatureRow(feature: Binding(
                    get: { feature },
                    set: { newValue in
                        if let index = project.features?.firstIndex(where: { $0.id == newValue.id }) {
                            project.features?[index] = newValue
                        }
                    }
                ))
                .swipeActions {
                    Button(role: .destructive) {
                        if let index = project.features?.firstIndex(where: { $0.id == feature.id }) {
                            project.deleteFeature(at: index)
                        }
                    } label: {
                        Label("Delete", systemImage: "trash")
                    }
                }
            }
            .onMove { sourceIndices, destinationIndex in
                withAnimation {
                    project.features?.move(fromOffsets: sourceIndices, toOffset: destinationIndex)
                    for (index, feature) in (project.features ?? []).enumerated() {
                        feature.displayOrder = index
                    }
                    project.objectWillChange.send()
                }
            }
        }
        .listStyle(.plain)
        .background(RoundedRectangle(cornerRadius: 8)
            .stroke(Color(.separatorColor), lineWidth: 1))
    }

    private func addFeature() {
        let newFeature = Feature(
            name: "New Feature",
            seq: (project.features?.count ?? 0) + 1,
            displayOrder: project.features?.count ?? 0,
            initials: ""
        )
        project.addFeature(newFeature)
    }
}
