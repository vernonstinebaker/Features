import Foundation

class AspectInfo: Codable, Hashable {
    @Published var subjectName: String {
        willSet {
             guard let undoManager = undoManager else { return }
             let oldValue = self.subjectName
             undoManager.registerUndo(withTarget: self) { target in
                target.subjectName = oldValue
            }
        }
    }
    @Published var activityName: String {
         willSet {
             guard let undoManager = undoManager else { return }
             let oldValue = self.activityName
             undoManager.registerUndo(withTarget: self) { target in
               target.activityName = oldValue
           }
        }
    }
    @Published var featureName: String {
        willSet {
            guard let undoManager = undoManager else { return }
             let oldValue = self.featureName
             undoManager.registerUndo(withTarget: self) { target in
               target.featureName = oldValue
            }
        }
    }
    @Published var milestoneName: String {
        willSet {
            guard let undoManager = undoManager else { return }
             let oldValue = self.milestoneName
            undoManager.registerUndo(withTarget: self) { target in
                target.milestoneName = oldValue
           }
        }
    }
    @Published var milestoneDefinitions: [MilestoneDefinition]? {
        willSet {
            guard let undoManager = undoManager else { return }
             let oldValue = self.milestoneDefinitions
            undoManager.registerUndo(withTarget: self) { target in
                target.milestoneDefinitions = oldValue
            }
             print("AspectInfo MilestoneDefinitions will set")
        }
        didSet {
             print("AspectInfo MilestoneDefinitions did set")
        }
    }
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

    init() {
        self.subjectName = "Subject Area"
        self.activityName = "Business Activity"
        self.featureName = "Feature"
        self.milestoneName = "Milestone"
        self.milestoneDefinitions = []
    }

    required init(from decoder: Decoder) throws {
           let container = try decoder.container(keyedBy: CodingKeys.self)
           subjectName = try container.decodeIfPresent(String.self, forKey: .subjectName) ?? "Subject Area"
           activityName = try container.decodeIfPresent(String.self, forKey: .activityName) ?? "Business Activity"
            featureName = try container.decodeIfPresent(String.self, forKey: .featureName) ?? "Feature"
           milestoneName = try container.decodeIfPresent(String.self, forKey: .milestoneName) ?? "Milestone"
            milestoneDefinitions = try container.decodeIfPresent([MilestoneDefinition].self, forKey: .milestoneDefinitions)
           extensionElements = try container.decodeIfPresent([String: String].self, forKey: .extensionElements)
           baseAttributes = try container.decodeIfPresent(BaseAttributes.self, forKey: .baseAttributes)
    }

      func encode(to encoder: Encoder) throws {
        var container = encoder.container(keyedBy: CodingKeys.self)
        try container.encode(subjectName, forKey: .subjectName)
        try container.encode(activityName, forKey: .activityName)
        try container.encode(featureName, forKey: .featureName)
        try container.encode(milestoneName, forKey: .milestoneName)
          try container.encodeIfPresent(milestoneDefinitions, forKey: .milestoneDefinitions)
          try container.encodeIfPresent(extensionElements, forKey: .extensionElements)
          try container.encodeIfPresent(baseAttributes, forKey: .baseAttributes)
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
    
    enum CodingKeys: String, CodingKey {
        case subjectName
        case activityName
        case featureName
        case milestoneName
        case milestoneDefinitions
        case extensionElements
        case baseAttributes
    }
}
