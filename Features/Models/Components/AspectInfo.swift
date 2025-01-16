import Foundation

class AspectInfo: Codable, Hashable {
    var subjectName: String
    var activityName: String
    var featureName: String
    var milestoneName: String
    var milestoneDefinitions: [MilestoneDefinition]?
    var extensionElements: [String: String]?
    var baseAttributes: BaseAttributes?

    init() {
        self.subjectName = "Subject Area"
        self.activityName = "Business Activity"
        self.featureName = "Feature"
        self.milestoneName = "Milestone"
        self.milestoneDefinitions = []
    }

    func addDefaultMilestones() {
        self.milestoneDefinitions = Self.defaultMilestones
    }

    static let defaultMilestones = [
        MilestoneDefinition(name: "Domain Walkthrough", effort: 1),
        MilestoneDefinition(name: "Design", effort: 40),
        MilestoneDefinition(name: "Design Inspection", effort: 3),
        MilestoneDefinition(name: "Code", effort: 45),
        MilestoneDefinition(name: "Code Inspection", effort: 10),
        MilestoneDefinition(name: "Promote to Build", effort: 1)
    ]

    enum ActivityStatus: String, Codable {
        case notStarted
        case inProgress
        case completed
    }

    // Conform to Hashable
    static func == (lhs: AspectInfo, rhs: AspectInfo) -> Bool {
        return lhs.subjectName == rhs.subjectName &&
               lhs.activityName == rhs.activityName &&
               lhs.featureName == rhs.featureName &&
               lhs.milestoneName == rhs.milestoneName &&
               lhs.milestoneDefinitions == rhs.milestoneDefinitions &&
               lhs.extensionElements == rhs.extensionElements &&
               lhs.baseAttributes == rhs.baseAttributes
    }

    func hash(into hasher: inout Hasher) {
        hasher.combine(subjectName)
        hasher.combine(activityName)
        hasher.combine(featureName)
        hasher.combine(milestoneName)
        hasher.combine(milestoneDefinitions)
        hasher.combine(extensionElements)
        hasher.combine(baseAttributes)
    }
}
