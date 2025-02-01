import SwiftUI

struct MilestoneRow: View {
    @ObservedObject var feature: Feature
    @State var milestone: Milestone
    let definition: MilestoneDefinition

    var body: some View {
        print("MilestoneRow: Drawing view for milestone: \(milestone.definition?.name ?? "unknown"), status: \(milestone.status?.rawValue ?? "unknown")")
        return HStack {
            Text(definition.name)
                .frame(maxWidth: .infinity, alignment: .leading)

            DatePicker("", selection: Binding(
                get: { milestone.planned ?? Date() },
                set: { milestone.planned = $0 }
            ), displayedComponents: .date)
            .datePickerStyle(.compact)
            .frame(width: 120)
            .labelsHidden()

             DatePicker("", selection: Binding(
                get: { milestone.actual ?? milestone.planned ?? Date() },
                set: { milestone.actual = $0 }
            ), displayedComponents: .date)
            .datePickerStyle(.compact)
            .frame(width: 120)
            .labelsHidden()

            MilestoneToggle(milestone: $milestone, feature: feature)
        }
        .padding(.vertical, 8)
    }
}
