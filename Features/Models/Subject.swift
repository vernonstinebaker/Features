import Foundation
import Combine

class Subject: FDDNode {
    @UndoablePublished var prefix: String?
    @UndoablePublished var activities: [Activity]?

    enum CodingKeys: String, CodingKey {
        case prefix
        case activities
        case progress
        case extensionElements
        case baseAttributes
    }

    required init(id: UUID = UUID(), name: String, activities: [Activity]? = nil) {
        self.prefix = nil
        self.activities = []
        super.init(id: id, name: name, type: .subject)
    }

    init(
        id: UUID = UUID(),
        name: String,
        prefix: String? = nil,
        activities: [Activity] = [],
        progress: Progress? = nil
    ) {
        self.prefix = prefix
        self.activities = activities
        super.init(id: id, name: name, type: .subject)
    }
    
    override var children: [FDDNode] {
        get { activities ?? [] }
        set { activities = newValue as? [Activity] ?? [] }
    }

    required init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        prefix = try container.decodeIfPresent(String.self, forKey: .prefix)
        activities = try container.decodeIfPresent([Activity].self, forKey: .activities) ?? []
        try super.init(from: decoder)
    }

    override func encode(to encoder: Encoder) throws {
        try super.encode(to: encoder)
        var container = encoder.container(keyedBy: CodingKeys.self)
        try container.encodeIfPresent(prefix, forKey: .prefix)
        try container.encodeIfPresent(activities, forKey: .activities)
    }

    static func == (lhs: Subject, rhs: Subject) -> Bool {
        return lhs.id == rhs.id &&
               lhs.prefix == rhs.prefix &&
               lhs.activities == rhs.activities
    }

    override func hash(into hasher: inout Hasher) {
        super.hash(into: &hasher)
        hasher.combine(prefix)
        hasher.combine(activities)
    }
}
