import SwiftUI

struct MilestoneToggle: View {
    @ObservedObject var feature: Feature
    let index: Int
    let definition: MilestoneDefinition  // Add this parameter

    var body: some View {
        Toggle(isOn: Binding(
            get: {
                guard let milestones = feature.milestones,
                      milestones.count > index else {
                    return false
                }
                return milestones[index].status == .complete
            },
            set: { isComplete in
                var milestones = feature.milestones ?? []
                while milestones.count <= index {
                    milestones.append(Milestone(planned: Date(), definition: definition))
                }
                milestones[index].status = isComplete ? .complete : .notStarted
                feature.milestones = milestones
            }
        )) {
            // Empty label to align the toggle properly
        }
        .frame(width: 80)
    }
}
