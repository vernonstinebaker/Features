import SwiftUI

struct FeatureView: View {
    @ObservedObject var feature: Feature
    @State private var isEditingMilestones: Bool = false

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 20) {
                generalInformationSection
                workPackageSection
                milestonesSection
            }
            .padding()
        }
        .onAppear {
            feature.updateMilestones()
        }
    }

    private var generalInformationSection: some View {
        GroupBox {
            VStack(alignment: .leading, spacing: 12) {
                FormField(title: "Name", text: $feature.name)
                
                FormField(
                    title: "Owner Initials",
                    text: Binding(
                        get: { feature.initials ?? "" },
                        set: { feature.initials = $0.isEmpty ? nil : $0 }
                    ),
                    isOptional: true
                )
            }
            .padding(.vertical, 8)
        } label: {
            Text("General Information")
                .font(.headline)
                .foregroundStyle(.secondary)
        }
    }

    private var workPackageSection: some View {
        Group {
            if let project = feature.findParentProject(),
               let workPackages = project.workPackages {
                GroupBox {
                    Picker("Work Package", selection: Binding(
                        get: { feature.workPackageId },
                        set: { newValue in
                            updateWorkPackageSelection(newValue, in: project)
                        }
                    )) {
                        Text("None").tag(nil as UUID?)
                        ForEach(workPackages) { workPackage in
                            Text(workPackage.name).tag(workPackage.id as UUID?)
                        }
                    }
                    .padding(.vertical, 8)
                } label: {
                    Text("Work Package")
                        .font(.headline)
                        .foregroundStyle(.secondary)
                }
            }
        }
    }

    private var milestonesSection: some View {
        GroupBox {
            VStack(spacing: 0) {
                // Header with "Milestones" title
                HStack {
                    Text("Milestones")
                        .font(.headline)
                    Spacer()
                }
                .padding(.bottom, 8)

                // Column Headers
                HStack {
                    Text("Name")
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                        .frame(maxWidth: .infinity, alignment: .leading)
                    Text("Planned")
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                        .frame(width: 120)
                    Text("Actual")
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                        .frame(width: 120)
                    Text("Complete")
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                        .frame(width: 80)
                }
                .padding(.horizontal, 8)
                .padding(.vertical, 6)
                .background(Color(.separatorColor).opacity(0.1))

                // Milestone Rows
                ScrollView {
                    VStack(spacing: 0) {
                        if let aspect = feature.findParentAspect(),
                           let definitions = aspect.info?.milestoneDefinitions {
                            ForEach(definitions.indices, id: \.self) { index in
                                milestoneRow(for: index, definitions: definitions)
                                Divider()
                            }
                        }
                    }
                }
                .frame(maxHeight: .infinity) // Take up available space
                .background(RoundedRectangle(cornerRadius: 8)
                    .stroke(Color(.separatorColor), lineWidth: 1))
            }
            .padding(.vertical, 8)
        } label: {
            Text("Milestones")
                .font(.headline)
                .foregroundStyle(.secondary)
        }
    }

    private func milestoneRow(for index: Int, definitions: [MilestoneDefinition]) -> some View {
        
        let milestoneBinding = Binding<Milestone>(
            get: {
                if let milestones = feature.milestones, index < milestones.count {
                    return milestones[index]
                } else {
                   return Milestone(definition: definitions[index])
                }
            },
            set: { newValue in
                if feature.milestones == nil {
                    feature.milestones = []
                }
                if feature.milestones!.count <= index {
                   feature.milestones!.append(newValue)
                } else {
                    feature.milestones![index] = newValue
                }
           }
        )
        
        return MilestoneRow(
            feature: feature,
            milestone: milestoneBinding,
            definition: definitions[index]
        )
    }

    // MARK: - Helper Functions
    private func updateWorkPackageSelection(_ newValue: UUID?, in project: Project) {
        if let oldId = feature.workPackageId,
           let oldIndex = project.workPackages?.firstIndex(where: { $0.id == oldId }) {
            let updatedWorkPackages = project.workPackages ?? []
            
            // Remove the feature ID from the old work package
            updatedWorkPackages[oldIndex].featureSeqs.removeAll { $0 == feature.id }
            project.workPackages = updatedWorkPackages
        }
        if let newId = newValue,
           let newIndex = project.workPackages?.firstIndex(where: { $0.id == newId }) {
            let updatedWorkPackages = project.workPackages ?? []
            
            // Append the feature ID to the new work package
            updatedWorkPackages[newIndex].featureSeqs.append(feature.id)
            project.workPackages = updatedWorkPackages
        }
        feature.workPackageId = newValue
    }
}
