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

            MilestoneToggle(feature: feature, milestone: $milestone)
        }
        .padding(.vertical, 8)
    }
}
