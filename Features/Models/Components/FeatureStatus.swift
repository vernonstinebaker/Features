import Foundation

enum FeatureStatus: String, Codable, CaseIterable {
    case notStarted = "Not Started"
    case inProgress = "In Progress"
    case attention = "Attention"
    case complete = "Complete"
    case blocked = "Blocked"
    case deferred = "Deferred"
    case inactive = "Inactive"
    
    var isComplete: Bool {
        self == .complete
    }
    
    var isActive: Bool {
        self == .inProgress
    }
    
    var canProgress: Bool {
        self == .notStarted || self == .blocked || self == .deferred
    }
}
