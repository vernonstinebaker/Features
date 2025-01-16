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

                        // Work Package Picker
                        if let project = (feature as FDDNode).findParentProject(),
                           let workPackages = project.workPackages {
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
                        }
                    }
                    .padding(.vertical, 8)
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
                        if let aspect = (feature as FDDNode).findParentAspect(),
                           let definitions = aspect.info?.milestoneDefinitions {
                            ForEach(definitions, id: \.name) { definition in
                                MilestoneRow(
                                    milestone: bindingForMilestone(named: definition.name),
                                    definition: definition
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
        let milestone = feature.milestones?.first { $0.definition?.name == name } ??
        Milestone(planned: Date(), definition: MilestoneDefinition(name: name, effort: 0))

        return Binding(
            get: { milestone },
            set: { newValue in
                if feature.milestones == nil {
                    feature.milestones = []
                }

                if let index = feature.milestones?.firstIndex(where: { $0.definition?.name == name }) {
                    feature.milestones?[index] = newValue
                } else {
                    feature.milestones?.append(newValue)
                }

                // Calculate progress based on completed milestone efforts
                if let aspect = (feature as FDDNode).findParentAspect(),
                   let definitions = aspect.info?.milestoneDefinitions {
                    let completedEffort = (feature.milestones ?? []).reduce(0) { total, milestone in
                        if milestone.status == .complete,
                           let definition = definitions.first(where: { $0.name == milestone.definition?.name }) {
                            return total + definition.effort
                        }
                        return total
                    }

                    feature.progress = Progress(
                        completed: completedEffort,
                        milestones: feature.milestones ?? []
                    )
                }
            }
        )
    }
}
