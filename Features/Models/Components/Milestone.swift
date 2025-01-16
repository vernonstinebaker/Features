import Foundation

struct Milestone: Codable, Equatable, Hashable {
    var planned: Date?
    var actual: Date?
    var status: StatusEnum?
    let definition: MilestoneDefinition?
    var extensionElements: [String: String]?
    var baseAttributes: BaseAttributes?

    init(
        planned: Date? = nil,
        definition: MilestoneDefinition,
        status: StatusEnum = .notstarted
    ) {
        self.definition = definition
        self.planned = planned
        self.status = status
        self.actual = nil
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
