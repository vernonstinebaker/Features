import SwiftUI

struct MilestoneToggle: View {
    @ObservedObject var feature: Feature
    let definition: MilestoneDefinition
    @EnvironmentObject var document: FeaturesDocument

    var body: some View {
        Toggle(isOn: Binding(
            get: {
                feature.milestones?.first(where: { $0.definition?.id == definition.id })?.status == .complete
            },
            set: { isComplete in
                if let milestones = feature.milestones {
                    if let index = milestones.firstIndex(where: { $0.definition?.id == definition.id }) {
                        milestones[index].status = isComplete ? .complete : .notStarted
                        feature.milestones = milestones
                    }
                }
            }
        )) {
        }
        .frame(width: 80)
    }
}
