import Foundation
import Combine

class Progress: Codable, Equatable, Hashable, ObservableObject {
    @Published var completed: Int {
        willSet {
            guard let undoManager = undoManager else { return }
            let oldValue = self.completed
            undoManager.registerUndo(withTarget: self) { target in
                target.completed = oldValue
            }
        }
    }
    var milestones: [Milestone]?
    
    weak var undoManager: UndoManager?

    init(completed: Int = 0, milestones: [Milestone]? = nil) {
        self.completed = completed
        self.milestones = milestones
    }
    
    enum CodingKeys: String, CodingKey {
           case completed
           case milestones
       }
    
    required init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        completed = try container.decode(Int.self, forKey: .completed)
        milestones = try container.decodeIfPresent([Milestone].self, forKey: .milestones)
    }
    
    func encode(to encoder: Encoder) throws {
           var container = encoder.container(keyedBy: CodingKeys.self)
           try container.encode(completed, forKey: .completed)
        try container.encodeIfPresent(milestones, forKey: .milestones)
    }
    
    func updateProgress(withDefinitions definitions: [MilestoneDefinition]) {
        guard let milestones = milestones else { return }
        let completedMilestones = milestones.filter { $0.status == .complete }.count
        self.completed = completedMilestones
    }
    
    static func == (lhs: Progress, rhs: Progress) -> Bool {
        return lhs.completed == rhs.completed &&
        lhs.milestones == rhs.milestones
    }

    func hash(into hasher: inout Hasher) {
        hasher.combine(completed)
        hasher.combine(milestones)
    }
}
