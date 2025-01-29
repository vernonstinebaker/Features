import Foundation
import Combine

class Subject: FDDNode {
    @Published var prefix: String? {
        willSet {
            guard let undoManager = undoManager else { return }
            let oldValue = self.prefix
            undoManager.registerUndo(withTarget: self) { target in
                target.prefix = oldValue
            }
        }
    }
    @Published var activities: [Activity]? {
        willSet {
            guard let undoManager = undoManager else { return }
            let oldValue = self.activities
            undoManager.registerUndo(withTarget: self) { target in
               target.activities = oldValue
            }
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
        self.extensionElements = extensionElements
        self.baseAttributes = baseAttributes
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
        extensionElements = try container.decodeIfPresent([String: String].self, forKey: .extensionElements)
         baseAttributes = try container.decodeIfPresent(BaseAttributes.self, forKey: .baseAttributes)
        try super.init(from: decoder)
    }

    override func encode(to encoder: Encoder) throws {
        try super.encode(to: encoder)
        var container = encoder.container(keyedBy: CodingKeys.self)
        try container.encodeIfPresent(prefix, forKey: .prefix)
        try container.encodeIfPresent(activities, forKey: .activities)
        try container.encodeIfPresent(extensionElements, forKey: .extensionElements)
         try container.encodeIfPresent(baseAttributes, forKey: .baseAttributes)
    }

    static func == (lhs: Subject, rhs: Subject) -> Bool {
        return lhs.id == rhs.id &&
               lhs.prefix == rhs.prefix &&
               lhs.activities == rhs.activities &&
               lhs.extensionElements == rhs.extensionElements &&
               lhs.baseAttributes == rhs.baseAttributes
    }

    override func hash(into hasher: inout Hasher) {
        super.hash(into: &hasher)
        hasher.combine(prefix)
        hasher.combine(activities)
        hasher.combine(extensionElements)
        hasher.combine(baseAttributes)
    }
    
    
    override func calculateProgress() -> Progress? {
         let childProgress = children.compactMap { $0.calculateProgress() }

         guard !childProgress.isEmpty else {
             print("No child progress for node \(name). Returning nil.")
             return nil
         }

         let totalEffort = childProgress.reduce(0) { $0 + ($1.total) }
         let completedEffort = childProgress.reduce(0) { $0 + ($1.completed) }

         print("Calculated progress for node \(name): \(completedEffort)/\(totalEffort).")
         return Progress(completed: completedEffort, total: totalEffort)
     }
    
//    override func notifyParent() {
//        DispatchQueue.main.async { [weak self] in
//            guard let self = self else { return }
//            print("Notifying parent of node \(self.name).")
//             self.parent?.notifyParent()
//        }
//    }
}
