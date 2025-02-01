import SwiftUI

struct MilestoneToggle: View {
    @Binding var milestone: Milestone
    @ObservedObject var feature: Feature

    var body: some View {
        Toggle(isOn: Binding(
            get: { milestone.status == .complete },
            set: { isComplete in
                print("MilestoneToggle: Toggle set to \(isComplete) for milestone \(milestone.definition?.name ?? "unknown")")
                
                guard let milestones = feature.milestones else { return }
                if let index = milestones.firstIndex(where: { $0.id == milestone.id }) {
                    milestones[index].status = isComplete ? .complete : .notstarted
                     print("MilestoneToggle: Status updated for \(milestone.definition?.name ?? "unknown") to \(isComplete ? StatusEnum.complete.rawValue : StatusEnum.notstarted.rawValue)")
                    feature.milestones = milestones
                   
                }
            }
        )) {
            // Empty label to align the toggle properly
        }
        .frame(width: 80)
    }
}
