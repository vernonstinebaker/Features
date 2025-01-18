import SwiftUI

struct OverallFeaturesList: View {
    @ObservedObject var project: Project
    @Binding var selectedNode: FDDNode?
    private let visibleRows = 6

    var body: some View {
        VStack(spacing: 0) {
            headerView
            columnHeaders
            featureList
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading) // Fill available space
        .padding(.horizontal) // Add horizontal padding for better spacing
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
        ScrollView {
            VStack(spacing: 0) {
                if let features = project.features {
                    ForEach(features.indices, id: \.self) { index in
                        let feature = features[index]
                        let featureBinding = Binding<Feature>(
                            get: { feature },
                            set: { newFeature in
                                project.features?[index] = newFeature
                            }
                        )
                        GenericRow(content: {
                            FeatureRow(feature: featureBinding)
                        }, onDelete: {
                            project.deleteFeature(at: index)
                        })
                        .onDrag {
                            return NSItemProvider(object: String(index) as NSString)
                        }
                        .onDrop(of: [.text], delegate: DropViewDelegate(
                            project: project,
                            currentIndex: index
                        ))
                    }
                    .onMove { source, destination in
                        project.features?.move(fromOffsets: source, toOffset: destination)
                        // Update display order
                        for (index, feature) in (project.features ?? []).enumerated() {
                            feature.displayOrder = index
                        }
                    }
                } else {
                    EmptyRow()
                }
            }
            .frame(maxWidth: .infinity) // Ensure the VStack fills the width
        }
        .frame(maxHeight: .infinity) // Ensure the ScrollView fills the height
        .background(RoundedRectangle(cornerRadius: 8)
            .stroke(Color(.separatorColor), lineWidth: 1))
    }

    private func addFeature() {
        let newFeature = Feature(
            name: "New Feature",
            seq: (project.features?.count ?? 0) + 1,
            displayOrder: project.features?.count ?? 0
        )
        project.addFeature(newFeature)
    }
}

struct DropViewDelegate: DropDelegate {
    let project: Project
    let currentIndex: Int

    func performDrop(info: DropInfo) -> Bool {
        guard let item = info.itemProviders(for: [.text]).first else { return false }
        item.loadObject(ofClass: NSString.self) { (data, _) in
            if let data = data as? String, let sourceIndex = Int(data) {
                DispatchQueue.main.async {
                    project.features?.move(fromOffsets: IndexSet(integer: sourceIndex), toOffset: currentIndex > sourceIndex ? currentIndex + 1 : currentIndex)
                    // Update display order
                    for (index, feature) in (project.features ?? []).enumerated() {
                        feature.displayOrder = index
                    }
                }
            }
        }
        return true
    }
}
