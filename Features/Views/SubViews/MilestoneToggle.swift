//
//  MilestoneToggle.swift
//  Features
//
//  Created by Vernon Stinebaker on 1/22/25.
//


import SwiftUI

struct MilestoneToggle: View {
    @ObservedObject var feature: Feature
    @Binding var milestone: Milestone

    var body: some View {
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
}