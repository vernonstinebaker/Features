import Foundation
import Combine

class MilestoneDefinition: Codable, Equatable, Hashable, ObservableObject, Identifiable {
    @UndoablePublished var name: String
    @UndoablePublished var effort: Int
    @UndoablePublished var description: String?
    let id: UUID

    init(name: String, effort: Int, description: String? = nil, id: UUID = UUID()) {
        self.name = name
        self.effort = effort
        self.description = description
        self.id = id
    }
    
    enum CodingKeys: String, CodingKey {
        case name
        case effort
        case description
        case id
    }
    
    required init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        name = try container.decode(String.self, forKey: .name)
        effort = try container.decode(Int.self, forKey: .effort)
        description = try container.decodeIfPresent(String.self, forKey: .description)
        id = try container.decode(UUID.self, forKey: .id)
    }
    
    func encode(to encoder: Encoder) throws {
        var container = encoder.container(keyedBy: CodingKeys.self)
        try container.encode(name, forKey: .name)
        try container.encode(effort, forKey: .effort)
        try container.encodeIfPresent(description, forKey: .description)
        try container.encode(id, forKey: .id)
    }
    
    static func == (lhs: MilestoneDefinition, rhs: MilestoneDefinition) -> Bool {
        return lhs.id == rhs.id
    }

    func hash(into hasher: inout Hasher) {
        hasher.combine(id)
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
