import SwiftUI

struct MilestoneRow: View {
    @ObservedObject var feature: Feature
    @Binding var milestone: Milestone
    let definition: MilestoneDefinition

    var body: some View {
        HStack {
            Text(definition.name)
                .frame(maxWidth: .infinity, alignment: .leading)
            
            DatePicker("", selection: Binding(
                get: { milestone.planned ?? Date() },
                set: { milestone.planned = $0 }
            ), displayedComponents: .date)
            .frame(width: 120)
            
            DatePicker("", selection: Binding(
                get: { milestone.actual ?? milestone.planned ?? Date() },
                set: { milestone.actual = $0 }
            ), displayedComponents: .date)
            .frame(width: 120)
            
            Toggle(isOn: Binding(
                get: { milestone.status == .complete },
                set: { isComplete in
                    if let index = feature.milestones?.firstIndex(where: { $0.id == milestone.id }) {
                        feature.markMilestoneComplete(at: index, isComplete: isComplete)
                    }
                }
            )) {
                // Empty label to align the toggle properly
            }
            .frame(width: 80)
        }
        .padding(.vertical, 8)
    }
}
