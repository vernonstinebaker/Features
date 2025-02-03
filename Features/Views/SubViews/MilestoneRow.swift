import SwiftUI

struct MilestoneRow: View {
    @ObservedObject var feature: Feature
    let definition: MilestoneDefinition
    let index: Int

    var body: some View {
        HStack {
            Text(definition.name)
                .frame(maxWidth: .infinity, alignment: .leading)

            // Ensure milestones array exists and has enough elements
            Group {
                if feature.milestones == nil || feature.milestones!.count <= index {
                    // Initialize milestones if needed
                    let _ = initializeMilestones()
                }
                
                DatePicker("", selection: Binding(
                    get: {
                        guard let milestones = feature.milestones,
                              milestones.count > index else {
                            return Date()
                        }
                        return milestones[index].planned ?? Date()
                    },
                    set: { newDate in
                        var milestones = feature.milestones ?? []
                        while milestones.count <= index {
                            milestones.append(Milestone(planned: Date(), definition: definition))
                        }
                        milestones[index].planned = newDate
                        feature.milestones = milestones
                    }
                ), displayedComponents: .date)
                .datePickerStyle(.compact)
                .frame(width: 120)
                .labelsHidden()

                DatePicker("", selection: Binding(
                    get: {
                        guard let milestones = feature.milestones,
                              milestones.count > index else {
                            return Date()
                        }
                        return milestones[index].actual ?? milestones[index].planned ?? Date()
                    },
                    set: { newDate in
                        var milestones = feature.milestones ?? []
                        while milestones.count <= index {
                            milestones.append(Milestone(planned: Date(), definition: definition))
                        }
                        milestones[index].actual = newDate
                        feature.milestones = milestones
                    }
                ), displayedComponents: .date)
                .datePickerStyle(.compact)
                .frame(width: 120)
                .labelsHidden()

                MilestoneToggle(feature: feature, index: index, definition: definition)
            }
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
        
        var milestones = feature.milestones!
        while milestones.count <= index {
            milestones.append(Milestone(planned: Date(), definition: definition))
        }
        feature.milestones = milestones
    }
}

