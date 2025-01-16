import Foundation

enum NodeType: String, Codable {
    case program = "Program"
    case project = "Project"
    case aspect = "Aspect"
    case subject = "Subject"
    case activity = "Activity"
    case feature = "Feature"

    var allowedChildTypes: [NodeType] {
        switch self {
        case .program:
            return [.project]
        case .project:
            return [.aspect]
        case .aspect:
            return [.subject]
        case .subject:
            return [.activity]
        case .activity:
            return [.feature]
        case .feature:
            return []
        }
    }

    var canBeRoot: Bool {
        switch self {
        case .program, .project:
            return true
        default:
            return false
        }
    }
}
