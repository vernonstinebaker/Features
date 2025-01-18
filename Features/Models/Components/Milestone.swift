import Foundation

struct Milestone: Codable, Equatable, Hashable {
    var id: UUID
    var planned: Date?
    var actual: Date?
    var status: StatusEnum?
    let definition: MilestoneDefinition?
    var extensionElements: [String: String]?
    var baseAttributes: BaseAttributes?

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

    var isOverdue: Bool {
        guard status != .complete,
              let planned = planned else { return false }
        return planned < Date()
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
