import SwiftUI

struct FeatureView: View {
    @ObservedObject var feature: Feature
    
    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 20) {
                // General Information Section
                GroupBox("General Information") {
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
                }
                
                // Work Package Section
                if let project = feature.findParentProject(),
                   let workPackages = project.workPackages {
                    GroupBox("Work Package") {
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
                    }
                }
                
                // Milestones Section
                GroupBox("Milestones") {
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
                                MilestoneRow(
                                    milestone: bindingForMilestone(named: definition.name),
                                    definition: definition,
                                    onStatusChange: { feature.updateProgress() } // Pass the closure
                                )
                                Divider()
                            }
                        }
                    }
                    .padding(.vertical, 8)
                }
            }
            .padding()
        }
    }
    
    private func bindingForMilestone(named name: String) -> Binding<Milestone> {
        guard let index = feature.milestones?.firstIndex(where: { $0.definition?.name == name }) else {
            fatalError("Milestone not found")
        }
        return Binding(
            get: { feature.milestones![index] },
            set: { feature.milestones![index] = $0 }
        )
    }
}
