import SwiftUI

struct MilestoneToggle: View {
    @Binding var milestone: Milestone
     @ObservedObject var feature: Feature

    var body: some View {
        Toggle(isOn: Binding(
            get: { milestone.status == .complete },
            set: { isComplete in
                milestone.status = isComplete ? .complete : .notstarted
                feature.milestones = feature.milestones
                
            }
        )) {
            // Empty label to align the toggle properly
        }
        .frame(width: 80)
    }
}
