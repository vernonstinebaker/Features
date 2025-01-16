import Foundation

struct Progress: Codable, Equatable, Hashable {
    var completed: Int
    var total: Int
    var milestones: [Milestone]?

    init(completed: Int = 0, total: Int = 0, milestones: [Milestone]? = nil) {
        self.completed = completed
        self.total = total
        self.milestones = milestones
    }

    mutating func updateProgress(withDefinitions definitions: [MilestoneDefinition]) {
        guard let milestones = milestones else { return }
        let completedMilestones = milestones.filter { $0.status == .complete }.count
        self.completed = completedMilestones
        self.total = definitions.count
    }
}
