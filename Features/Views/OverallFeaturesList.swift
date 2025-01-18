import SwiftUI

struct OverallFeaturesList: View {
    @ObservedObject var project: Project
    @Binding var selectedNode: FDDNode?
    @State private var draggedFeature: Feature? = nil // Track the dragged feature
    @State private var dropTargetIndex: Int? = nil // Track the current drop target index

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
        ScrollView {
            VStack(spacing: 0) {
                // Add a top drop target for inserting at the beginning of the list
                if dropTargetIndex == 0 {
                    dropTargetView
                }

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
                            // Store the dragged feature
                            draggedFeature = feature
                            return NSItemProvider(object: String(index) as NSString)
                        }
                        .onDrop(of: [.text], delegate: DropViewDelegate(
                            project: project,
                            currentIndex: index,
                            draggedFeature: $draggedFeature,
                            dropTargetIndex: $dropTargetIndex
                        ))
                        .background(
                            Group {
                                if dropTargetIndex == index {
                                    Color.accentColor.opacity(0.1) // Highlight the drop target
                                } else if draggedFeature == feature {
                                    Color.accentColor.opacity(0.05) // Highlight the dragged feature
                                } else {
                                    Color.clear
                                }
                            }
                        )

                        // Add a drop target below each row
                        if dropTargetIndex == index + 1 {
                            dropTargetView
                        }
                    }
                } else {
                    EmptyRow()
                }

                // Add a bottom drop target for inserting at the end of the list
                if dropTargetIndex == (project.features?.count ?? 0) {
                    dropTargetView
                }
            }
            .frame(maxWidth: .infinity)
        }
        .frame(maxHeight: .infinity)
        .background(RoundedRectangle(cornerRadius: 8)
            .stroke(Color(.separatorColor), lineWidth: 1))
    }

    private var dropTargetView: some View {
        Rectangle()
            .fill(Color.accentColor.opacity(0.2))
            .frame(height: 4)
            .padding(.horizontal, 8)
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
    @Binding var draggedFeature: Feature?
    @Binding var dropTargetIndex: Int?

    func dropEntered(info: DropInfo) {
        // Update the drop target index when dragging over a row
        dropTargetIndex = currentIndex
    }

    func dropExited(info: DropInfo) {
        // Clear the drop target index when dragging exits the row
        dropTargetIndex = nil
    }

    func performDrop(info: DropInfo) -> Bool {
        guard let draggedFeature = draggedFeature else { return false }
        guard let features = project.features else { return false }
        guard let sourceIndex = features.firstIndex(where: { $0.id == draggedFeature.id }) else { return false }

        // Move the feature
        withAnimation {
            project.features?.move(
                fromOffsets: IndexSet(integer: sourceIndex),
                toOffset: currentIndex > sourceIndex ? currentIndex : currentIndex + 1
            )
            // Update display order
            for (index, feature) in (project.features ?? []).enumerated() {
                feature.displayOrder = index
            }
        }

        // Clear the dragged feature and drop target index
        self.draggedFeature = nil
        self.dropTargetIndex = nil
        return true
    }
}
