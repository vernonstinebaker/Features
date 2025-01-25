import Foundation
import Combine

class Milestone: Codable, Equatable, Hashable, ObservableObject {
    let id: UUID
    @Published var planned: Date? {
        willSet {
             guard let undoManager = undoManager else { return }
             let oldValue = self.planned
            undoManager.registerUndo(withTarget: self) { target in
                target.planned = oldValue
            }
        }
    }
    @Published var actual: Date? {
        willSet {
             guard let undoManager = undoManager else { return }
            let oldValue = self.actual
            undoManager.registerUndo(withTarget: self) { target in
                target.actual = oldValue
            }
        }
    }
    @Published var status: StatusEnum? {
        willSet {
             guard let undoManager = undoManager else { return }
            let oldValue = self.status
             undoManager.registerUndo(withTarget: self) { target in
               target.status = oldValue
           }
        }
    }
    let definition: MilestoneDefinition?
    @Published var extensionElements: [String: String]? {
        willSet {
             guard let undoManager = undoManager else { return }
            let oldValue = self.extensionElements
             undoManager.registerUndo(withTarget: self) { target in
                target.extensionElements = oldValue
            }
        }
    }
    @Published var baseAttributes: BaseAttributes? {
          willSet {
              guard let undoManager = undoManager else { return }
             let oldValue = self.baseAttributes
             undoManager.registerUndo(withTarget: self) { target in
               target.baseAttributes = oldValue
            }
        }
    }
    
    weak var undoManager: UndoManager?

    init(
        id: UUID = UUID(),
        planned: Date? = nil,
        definition: MilestoneDefinition,
        status: StatusEnum = .notstarted,
        actual: Date? = nil,
        extensionElements: [String: String]? = nil,
        baseAttributes: BaseAttributes? = nil
    ) {
        self.id = id
        self.planned = planned
        self.definition = definition
        self.status = status
        self.actual = actual
        self.extensionElements = extensionElements
        self.baseAttributes = baseAttributes
    }
    
    enum CodingKeys: String, CodingKey {
        case id
        case planned
        case actual
        case status
        case definition
        case extensionElements
        case baseAttributes
    }
    
    required init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        id = try container.decode(UUID.self, forKey: .id)
        planned = try container.decodeIfPresent(Date.self, forKey: .planned)
        actual = try container.decodeIfPresent(Date.self, forKey: .actual)
        status = try container.decodeIfPresent(StatusEnum.self, forKey: .status)
        definition = try container.decodeIfPresent(MilestoneDefinition.self, forKey: .definition)
        extensionElements = try container.decodeIfPresent([String: String].self, forKey: .extensionElements)
        baseAttributes = try container.decodeIfPresent(BaseAttributes.self, forKey: .baseAttributes)
    }
    
    func encode(to encoder: Encoder) throws {
        var container = encoder.container(keyedBy: CodingKeys.self)
        try container.encode(id, forKey: .id)
        try container.encodeIfPresent(planned, forKey: .planned)
        try container.encodeIfPresent(actual, forKey: .actual)
        try container.encodeIfPresent(status, forKey: .status)
        try container.encodeIfPresent(definition, forKey: .definition)
        try container.encodeIfPresent(extensionElements, forKey: .extensionElements)
        try container.encodeIfPresent(baseAttributes, forKey: .baseAttributes)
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
               lhs.definition == rhs.definition &&
               lhs.extensionElements == rhs.extensionElements &&
                lhs.baseAttributes == rhs.baseAttributes
    }

    func hash(into hasher: inout Hasher) {
        hasher.combine(id)
        hasher.combine(planned)
        hasher.combine(actual)
        hasher.combine(status)
        hasher.combine(definition)
        hasher.combine(extensionElements)
         hasher.combine(baseAttributes)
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
