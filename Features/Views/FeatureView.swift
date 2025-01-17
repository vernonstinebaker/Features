import SwiftUI

struct FeatureView: View {
    @ObservedObject var feature: Feature
    
    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 20) {
                // General Information Section
                GroupBox {
                    VStack(alignment: .leading, spacing: 12) {
                        // Feature Name
                        TextField("Name", text: Binding(
                            get: { feature.name },
                            set: { feature.name = $0 }
                        ))
                        .textFieldStyle(.roundedBorder)
                        
                        // Owner Initials
                        TextField("Owner Initials", text: Binding(
                            get: { feature.initials ?? "" },
                            set: { feature.initials = $0 }
                        ))
                        .textFieldStyle(.roundedBorder)
                    }
                    .padding(.vertical, 8)
                } label: {
                    Text("General Information")
                        .font(.headline)
                        .foregroundStyle(.secondary)
                }
                
                // Work Package Section
                if let project = feature.findParentProject(),
                   let workPackages = project.workPackages {
                    GroupBox {
                        Picker("Work Package", selection: Binding(
                            get: { feature.workPackageId },
                            set: { newValue in
                                if let oldId = feature.workPackageId,
                                   let oldIndex = project.workPackages?.firstIndex(where: { $0.id == oldId }) {
                                    let updatedWorkPackages = project.workPackages ?? []
                                    updatedWorkPackages[oldIndex].featureSeqs.removeAll { $0 == feature.seq }
                                    project.workPackages = updatedWorkPackages
                                }
                                if let newId = newValue,
                                   let newIndex = project.workPackages?.firstIndex(where: { $0.id == newId }) {
                                    let updatedWorkPackages = project.workPackages ?? []
                                    updatedWorkPackages[newIndex].featureSeqs.append(feature.seq)
                                    project.workPackages = updatedWorkPackages
                                }
                                feature.workPackageId = newValue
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
                
                // Milestones Section
                GroupBox {
                    VStack(spacing: 0) {
                        // Milestone Header
                        HStack {
                            Text("Milestone")
                                .frame(maxWidth: .infinity, alignment: .leading)
                            Text("Planned")
                                .frame(width: 120)
                            Text("Actual")
                                .frame(width: 120)
                            Text("Complete")
                                .frame(width: 80)
                        }
                        .padding(.vertical, 8)
                        .background(Color(.separatorColor).opacity(0.1))
                        
                        // Milestone Rows
                        if let aspect = feature.findParentAspect(),
                           let definitions = aspect.info?.milestoneDefinitions {
                            ForEach(definitions, id: \.name) { definition in
                                GenericMilestoneRow(
                                    milestone: bindingForMilestone(named: definition.name),
                                    definition: definition,
                                    parentFeature: feature
                                )
                                Divider()
                            }
                        }
                    }
                    .padding(.vertical, 8)
                } label: {
                    Text("Milestones")
                        .font(.headline)
                        .foregroundStyle(.secondary)
                }
            }
            .padding()
        }
    }
    
    private func bindingForMilestone(named name: String) -> Binding<Milestone> {
        // Ensure milestones array exists
        if feature.milestones == nil {
            feature.milestones = []
        }

        // Find the milestone by name
        if let index = feature.milestones?.firstIndex(where: { $0.definition?.name == name }) {
            // Return a binding to the existing milestone
            return Binding(
                get: { feature.milestones![index] },
                set: { feature.milestones![index] = $0 }
            )
        } else {
           // Create a new milestone if it doesn't exist
            guard let aspect = feature.findParentAspect(),
                  let definition = aspect.info?.milestoneDefinitions?.first(where: { $0.name == name }) else {
                // If no definition is found, return a dummy milestone (this should not happen in normal usage)
                fatalError("Milestone definition not found \(name)")
            }
            
            // Create a new milestone based on the definition
            let newMilestone = Milestone(planned: Date(), definition: definition)
            feature.milestones?.append(newMilestone)

            // Get the index of the newly added milestone
            guard let milestoneIndex = feature.milestones?.firstIndex(where: { $0.definition?.name == name }) else {
                fatalError("Failed to find milestone after adding it.")
            }
            
            // Return a binding to the newly added milestone
            return Binding(
                get: { feature.milestones![milestoneIndex] },
                set: { feature.milestones![milestoneIndex] = $0 }
            )
        }
    }
}
