import SwiftUI

struct MilestoneToggle: View {
    @Binding var milestone: Milestone
    @ObservedObject var feature: Feature

    var body: some View {
        Toggle(isOn: Binding(
            get: { milestone.status == .complete },
            set: { isComplete in
                 
                guard let milestones = feature.milestones else { return }
                if let index = milestones.firstIndex(where: { $0.id == milestone.id }) {
                   milestones[index].status = isComplete ? .complete : .notStarted
                     feature.milestones = milestones
                    feature.objectWillChange.send()
                }
                
            }
        )) {
            // Empty label to align the toggle properly
        }
        .frame(width: 80)
    }
}
