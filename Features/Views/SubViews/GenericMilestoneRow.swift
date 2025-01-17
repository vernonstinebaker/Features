//
//  GenericMilestoneRow.swift
//  Features
//
//  Created by Vernon Stinebaker on 1/17/25.
//


import SwiftUI

struct GenericMilestoneRow: View {
    @Binding var milestone: Milestone
    let definition: MilestoneDefinition
    let parentFeature: Feature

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
                    _ = parentFeature.calculateProgress()
                }
            ))
            .labelsHidden()
            .frame(width: 80)
        }
        .padding(.vertical, 4)
    }
}