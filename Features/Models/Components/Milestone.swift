import Foundation
import Combine

class Milestone: Codable, Equatable, Hashable, ObservableObject {
    let id: UUID
    @UndoablePublished var planned: Date?
    @UndoablePublished var actual: Date?
    @UndoablePublished var status: StatusEnum?
    let definition: MilestoneDefinition?
    
    weak var undoManager: UndoManager?

    init(
        id: UUID = UUID(),
        planned: Date? = nil,
        definition: MilestoneDefinition,
        status: StatusEnum = .notstarted,
        actual: Date? = nil
    ) {
        self.id = id
        self.planned = planned
        self.definition = definition
        self.status = status
        self.actual = actual
    }
    
    enum CodingKeys: String, CodingKey {
        case id
        case planned
        case actual
        case status
        case definition
    }
    
    required init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        id = try container.decode(UUID.self, forKey: .id)
        planned = try container.decodeIfPresent(Date.self, forKey: .planned)
        actual = try container.decodeIfPresent(Date.self, forKey: .actual)
        status = try container.decodeIfPresent(StatusEnum.self, forKey: .status)
        definition = try container.decodeIfPresent(MilestoneDefinition.self, forKey: .definition)
    }
    
    func encode(to encoder: Encoder) throws {
        var container = encoder.container(keyedBy: CodingKeys.self)
        try container.encode(id, forKey: .id)
        try container.encodeIfPresent(planned, forKey: .planned)
        try container.encodeIfPresent(actual, forKey: .actual)
        try container.encodeIfPresent(status, forKey: .status)
        try container.encodeIfPresent(definition, forKey: .definition)
    }

    var isOverdue: Bool {
        guard status != .complete,
              let planned = planned else { return false }
        return planned < Date()
    }
    
    static func == (lhs: Milestone, rhs: Milestone) -> Bool {
        return lhs.id == rhs.id &&
               lhs.planned == rhs.planned &&
               lhs.actual == rhs.actual &&
               lhs.status == rhs.status &&
               lhs.definition == rhs.definition 
    }

    func hash(into hasher: inout Hasher) {
        hasher.combine(id)
        hasher.combine(planned)
        hasher.combine(actual)
        hasher.combine(status)
        hasher.combine(definition)
    }
}

enum StatusEnum: String, Codable, Equatable, Hashable {
    case notstarted = "Not Started"
    case inprogress = "In Progress"
    case complete = "Complete"
    case blocked = "Blocked"
    case deferred = "Deferred"
    case inactive = "Inactive"
}
