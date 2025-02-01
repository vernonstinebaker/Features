import Foundation
import Combine

class MilestoneDefinition: Codable, Equatable, Hashable, ObservableObject {
    @Published var name: String {
        willSet {
            objectWillChange.send()
            guard let undoManager = undoManager else { return }
            let oldValue = self.name
            undoManager.registerUndo(withTarget: self) { target in
                target.name = oldValue
            }
        }
    }
    @Published var effort: Int {
        willSet {
            objectWillChange.send()
            guard let undoManager = undoManager else { return }
            let oldValue = self.effort
            undoManager.registerUndo(withTarget: self) { target in
                target.effort = oldValue
            }
        }
    }
    @Published var description: String? {
        willSet {
            objectWillChange.send()
            guard let undoManager = undoManager else { return }
            let oldValue = self.description
            undoManager.registerUndo(withTarget: self) { target in
                target.description = oldValue
            }
        }
    }
    
    weak var undoManager: UndoManager?

    init(name: String, effort: Int, description: String? = nil) {
        self.name = name
        self.effort = effort
        self.description = description
    }
    
    enum CodingKeys: String, CodingKey {
        case name
        case effort
        case description
    }
    
    required init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        name = try container.decode(String.self, forKey: .name)
        effort = try container.decode(Int.self, forKey: .effort)
        description = try container.decodeIfPresent(String.self, forKey: .description)
    }
    
    func encode(to encoder: Encoder) throws {
        var container = encoder.container(keyedBy: CodingKeys.self)
        try container.encode(name, forKey: .name)
        try container.encode(effort, forKey: .effort)
        try container.encodeIfPresent(description, forKey: .description)
    }
    
    static func == (lhs: MilestoneDefinition, rhs: MilestoneDefinition) -> Bool {
        return lhs.name == rhs.name &&
        lhs.effort == rhs.effort &&
        lhs.description == rhs.description
    }

    func hash(into hasher: inout Hasher) {
        hasher.combine(name)
        hasher.combine(effort)
        hasher.combine(description)
    }
    
    static let defaultMilestones = [
        MilestoneDefinition(name: "Domain Walkthrough", effort: 1),
        MilestoneDefinition(name: "Design", effort: 40),
        MilestoneDefinition(name: "Design Inspection", effort: 3),
        MilestoneDefinition(name: "Code", effort: 45),
        MilestoneDefinition(name: "Code Inspection", effort: 10),
        MilestoneDefinition(name: "Promote to Build", effort: 1)
    ]
}
