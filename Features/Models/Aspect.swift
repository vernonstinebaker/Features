import Foundation
import Combine

class Aspect: FDDNode {
    @Published var info: AspectInfo? {
        willSet {
            guard let undoManager = undoManager else { return }
            let oldValue = self.info
            undoManager.registerUndo(withTarget: self) { target in
                target.info = oldValue
            }
             print("Aspect Info will set \(self.name)")
        }
        didSet {
              print("Aspect Info did set \(self.name)")
        }
    }
    @Published var subjects: [Subject] = [] {
        willSet {
            guard let undoManager = undoManager else { return }
            let oldValue = self.subjects
            undoManager.registerUndo(withTarget: self) { target in
                target.subjects = oldValue
            }
              print("Aspect Subjects will set \(self.name)")
        }
         didSet {
               print("Aspect Subjects did set \(self.name)")
         }
    }
    @Published var progress: Progress?
    @Published var extensionElements: [String: String]? {
        willSet {
            guard let undoManager = undoManager else { return }
             let oldValue = self.extensionElements
             undoManager.registerUndo(withTarget: self) { target in
                target.extensionElements = oldValue
             }
              print("Aspect ExtensionElements will set \(self.name)")
        }
        didSet {
             print("Aspect ExtensionElements did set \(self.name)")
        }
    }
    @Published var baseAttributes: BaseAttributes? {
         willSet {
             guard let undoManager = undoManager else { return }
             let oldValue = self.baseAttributes
             undoManager.registerUndo(withTarget: self) { target in
                target.baseAttributes = oldValue
             }
              print("Aspect BaseAttributes will set \(self.name)")
         }
         didSet {
             print("Aspect BaseAttributes did set \(self.name)")
         }
    }

    enum CodingKeys: String, CodingKey {
        case info
        case subjects
        case progress
        case extensionElements
        case baseAttributes
    }

    required init(id: UUID = UUID(), name: String) {
        info = nil
        subjects = []
        progress = nil
        extensionElements = nil
        baseAttributes = nil
        super.init(id: id, name: name, type: .aspect)
    }

    init(
        id: UUID = UUID(),
        name: String,
        info: AspectInfo? = nil,
        subjects: [Subject] = [],
        progress: Progress? = nil,
        extensionElements: [String: String]? = nil,
        baseAttributes: BaseAttributes? = nil
    ) {
        self.info = info
        self.subjects = subjects
        self.progress = progress
        self.extensionElements = extensionElements
        self.baseAttributes = baseAttributes
        super.init(id: id, name: name, type: .aspect)
    }
    
    override var children: [FDDNode] {
        get { subjects }
        set { subjects = newValue as? [Subject] ?? [] }
    }

    required init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        info = try container.decodeIfPresent(AspectInfo.self, forKey: .info)
        subjects = try container.decodeIfPresent([Subject].self, forKey: .subjects) ?? []
        progress = try container.decodeIfPresent(Progress.self, forKey: .progress)
        extensionElements = try container.decodeIfPresent([String: String].self, forKey: .extensionElements)
        baseAttributes = try container.decodeIfPresent(BaseAttributes.self, forKey: .baseAttributes)
        try super.init(from: decoder)
    }

    override func encode(to encoder: Encoder) throws {
        try super.encode(to: encoder)
        var container = encoder.container(keyedBy: CodingKeys.self)
        try container.encodeIfPresent(info, forKey: .info)
        try container.encodeIfPresent(subjects, forKey: .subjects)
        try container.encodeIfPresent(progress, forKey: .progress)
        try container.encodeIfPresent(extensionElements, forKey: .extensionElements)
        try container.encodeIfPresent(baseAttributes, forKey: .baseAttributes)
    }

    static func == (lhs: Aspect, rhs: Aspect) -> Bool {
        return lhs.id == rhs.id &&
               lhs.info == rhs.info &&
               lhs.subjects == rhs.subjects &&
               lhs.progress == rhs.progress &&
               lhs.extensionElements == rhs.extensionElements &&
               lhs.baseAttributes == rhs.baseAttributes
    }

    override func hash(into hasher: inout Hasher) {
        super.hash(into: &hasher)
        hasher.combine(info)
        hasher.combine(subjects)
        hasher.combine(progress)
        hasher.combine(extensionElements)
        hasher.combine(baseAttributes)
    }
    
    func addNewMilestone() {
        guard let undoManager = undoManager else { return }
        guard let info = self.info else { return }
        let oldDefinitions = info.milestoneDefinitions ?? []
        
        let newMilestone = MilestoneDefinition(name: "New Milestone", effort: 0)
       
        if self.info?.milestoneDefinitions == nil {
            self.info?.milestoneDefinitions = []
        }
        
        self.info?.milestoneDefinitions?.append(newMilestone)
        
        undoManager.registerUndo(withTarget: self) { target in
            target.info?.milestoneDefinitions = oldDefinitions
        }
         print("Aspect addNewMilestone \(self.name)")
    }
    
    func addDefaultMilestones() {
        guard let undoManager = undoManager else { return }
        guard let info = self.info else { return }
        let oldDefinitions = info.milestoneDefinitions ?? []
        
       
        self.info?.addDefaultMilestones()
        
        undoManager.registerUndo(withTarget: self) { target in
            target.info?.milestoneDefinitions = oldDefinitions
       }
         print("Aspect addDefaultMilestones \(self.name)")
    }
    
    func deleteMilestoneDefinition(at index: Int) {
        guard let undoManager = undoManager, let definitions = self.info?.milestoneDefinitions else { return }
        
        let oldDefinitions = definitions
    
        
        self.info?.milestoneDefinitions?.remove(at: index)
        
        undoManager.registerUndo(withTarget: self) { target in
            target.info?.milestoneDefinitions = oldDefinitions
        }
        print("Aspect deleteMilestoneDefinition \(self.name)")
    }
    
    func updateMilestoneDefinition(at index: Int, with newValue: MilestoneDefinition) {
        guard let undoManager = undoManager,
              let definitions = self.info?.milestoneDefinitions else { return }
        
         let oldDefinition = definitions[index]

        if self.info?.milestoneDefinitions == nil {
            self.info?.milestoneDefinitions = []
        }
         
        let currentEffort = (self.info?.milestoneDefinitions?.reduce(0) { $0 + $1.effort } ?? 0) - (self.info?.milestoneDefinitions?[index].effort ?? 0)

         if currentEffort + newValue.effort <= 100 {
            self.info?.milestoneDefinitions?[index] = newValue
         }
        
        undoManager.registerUndo(withTarget: self) { target in
            if let definitions = target.info?.milestoneDefinitions,
               index < definitions.count {
                target.info?.milestoneDefinitions?[index] = oldDefinition
            }
        }
         print("Aspect updateMilestoneDefinition \(self.name)")
    }
}
