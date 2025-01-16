import Foundation

struct MilestoneDefinition: Codable, Equatable, Hashable {
    var name: String
    var effort: Int
    var description: String?
    var extensionElements: [String: String]?
    var baseAttributes: BaseAttributes?

    init(name: String, effort: Int, description: String? = nil) {
        self.name = name
        self.effort = effort
        self.description = description
    }
}
