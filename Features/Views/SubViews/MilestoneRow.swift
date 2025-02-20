import SwiftUI

struct MilestoneRow: View {
    @ObservedObject var feature: Feature
    let definition: MilestoneDefinition
    let index: Int
    @EnvironmentObject var document: FeaturesDocument

    var body: some View {
        HStack {
            Text(definition.name)
                .frame(maxWidth: .infinity, alignment: .leading)

            DatePicker("", selection: Binding(
                get: {
                    guard let milestones = feature.milestones, milestones.count > index else {
                        return Date()
                    }
                    return milestones[index].planned ?? Date()
                },
                set: { newDate in
                    updateMilestone(at: index, planned: newDate)
                }
            ), displayedComponents: .date)
            .datePickerStyle(.compact)
            .frame(width: 120)
            .labelsHidden()

            DatePicker("", selection: Binding(
                get: {
                    guard let milestones = feature.milestones, milestones.count > index else {
                        return Date()
                    }
                    return milestones[index].actual ?? milestones[index].planned ?? Date()
                },
                set: { newDate in
                    updateMilestone(at: index, actual: newDate)
                }
            ), displayedComponents: .date)
            .datePickerStyle(.compact)
            .frame(width: 120)
            .labelsHidden()

            MilestoneToggle(feature: feature, definition: definition)
        }
        .padding(.vertical, 8)
        .onAppear {
            initializeMilestones()
        }
    }

    private func initializeMilestones() {
        if feature.milestones == nil {
            feature.milestones = []
        }
        while feature.milestones!.count <= index {
            feature.milestones!.append(Milestone(planned: Date(), definition: definition))
        }
    }

    private func updateMilestone(at index: Int, planned: Date? = nil, actual: Date? = nil) {
        var milestones = feature.milestones ?? []
        while milestones.count <= index {
            milestones.append(Milestone(planned: Date(), definition: definition))
        }
        if let planned = planned {
            milestones[index].planned = planned
        }
        if let actual = actual {
            milestones[index].actual = actual
        }
        feature.milestones = milestones
    }
}
