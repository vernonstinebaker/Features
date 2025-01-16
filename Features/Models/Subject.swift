import Foundation

class Subject: FDDNode {
    @Published var prefix: String?
    @Published var activities: [Activity]?
    @Published var progress: Progress?
    @Published var extensionElements: [String: String]?
    @Published var baseAttributes: BaseAttributes?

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
        self.progress = nil
        self.extensionElements = nil
        self.baseAttributes = nil
        super.init(id: id, name: name, type: .subject)
    }

    init(
        id: UUID = UUID(),
        name: String,
        prefix: String? = nil,
        activities: [Activity] = [],
        progress: Progress? = nil,
        extensionElements: [String: String]? = nil,
        baseAttributes: BaseAttributes? = nil
    ) {
        self.prefix = prefix
        self.activities = activities
        self.progress = progress
        self.extensionElements = extensionElements
        self.baseAttributes = baseAttributes
        super.init(id: id, name: name, type: .subject)
    }
    
    override var children: [FDDNode] {
        get { activities ?? [] } // Fix: Return an empty array if activities is nil
        set { activities = newValue as? [Activity] ?? [] }
    }

    required init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        prefix = try container.decodeIfPresent(String.self, forKey: .prefix)
        activities = try container.decodeIfPresent([Activity].self, forKey: .activities) ?? []
        progress = try container.decodeIfPresent(Progress.self, forKey: .progress)
        extensionElements = try container.decodeIfPresent([String: String].self, forKey: .extensionElements)
        baseAttributes = try container.decodeIfPresent(BaseAttributes.self, forKey: .baseAttributes)
        try super.init(from: decoder)
    }

    override func encode(to encoder: Encoder) throws {
        try super.encode(to: encoder)
        var container = encoder.container(keyedBy: CodingKeys.self)
        try container.encodeIfPresent(prefix, forKey: .prefix)
        try container.encodeIfPresent(activities, forKey: .activities)
        try container.encodeIfPresent(progress, forKey: .progress)
        try container.encodeIfPresent(extensionElements, forKey: .extensionElements)
        try container.encodeIfPresent(baseAttributes, forKey: .baseAttributes)
    }

    static func == (lhs: Subject, rhs: Subject) -> Bool {
        return lhs.id == rhs.id &&
               lhs.prefix == rhs.prefix &&
               lhs.activities == rhs.activities &&
               lhs.progress == rhs.progress &&
               lhs.extensionElements == rhs.extensionElements &&
               lhs.baseAttributes == rhs.baseAttributes
    }

    override func hash(into hasher: inout Hasher) {
        super.hash(into: &hasher)
        hasher.combine(prefix)
        hasher.combine(activities)
        hasher.combine(progress)
        hasher.combine(extensionElements)
        hasher.combine(baseAttributes)
    }
}
