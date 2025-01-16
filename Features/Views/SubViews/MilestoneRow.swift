import SwiftUI

struct MilestoneRow: View {
    @Binding var milestone: Milestone
    let definition: MilestoneDefinition
    let onStatusChange: () -> Void // Add this closure

    var body: some View {
        HStack {
            Text(definition.name)
                .lineLimit(1)
                .frame(maxWidth: .infinity, alignment: .leading)

            // Planned Date
            DatePicker(
                "",
                selection: Binding(
                    get: { milestone.planned ?? Date() },
                    set: { milestone.planned = $0 }
                ),
                displayedComponents: [.date]
            )
            .labelsHidden()
            .frame(width: 120)

            // Actual Date
            DatePicker(
                "",
                selection: Binding(
                    get: { milestone.actual ?? Date() },
                    set: { milestone.actual = $0 }
                ),
                displayedComponents: [.date]
            )
            .labelsHidden()
            .frame(width: 120)

            // Complete Toggle
            Toggle("", isOn: Binding(
                get: { milestone.status == .complete },
                set: {
                    milestone.status = $0 ? .complete : .notstarted
                    onStatusChange() // Call the closure instead of updating progress directly
                }
            ))
            .labelsHidden()
            .frame(width: 80)
        }
        .padding(.vertical, 4)
    }
}
