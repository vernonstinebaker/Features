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
            }
        }
        @Published var subjects: [Subject] = []
        @Published var progress: Progress? {
            willSet {
                guard let undoManager = undoManager else { return }
                let oldValue = self.progress
                undoManager.registerUndo(withTarget: self) { target in
                    target.progress = oldValue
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
        objectWillChange.send()
        
        if info == nil {
            info = AspectInfo()
        }
        
        let oldInfo = info
        let newMilestone = MilestoneDefinition(name: "New Milestone", effort: 0)
        
        if info?.milestoneDefinitions == nil {
            info?.milestoneDefinitions = []
        }
        
        info?.milestoneDefinitions?.append(newMilestone)
        
        undoManager?.registerUndo(withTarget: self) { target in
            target.objectWillChange.send()
            target.info = oldInfo
        }
    }
    
    func addDefaultMilestones() {
        objectWillChange.send()
        
        if info == nil {
            info = AspectInfo()
        }
        
        let oldInfo = info
        info?.addDefaultMilestones()
        
        undoManager?.registerUndo(withTarget: self) { target in
            target.objectWillChange.send()
            target.info = oldInfo
        }
    }
    
    func deleteMilestoneDefinition(at index: Int) {
        objectWillChange.send()
        guard (info?.milestoneDefinitions) != nil else { return }
        
        let oldInfo = info
        info?.milestoneDefinitions?.remove(at: index)
        
        undoManager?.registerUndo(withTarget: self) { target in
            target.objectWillChange.send()
            target.info = oldInfo
        }
    }
    
    func updateMilestoneDefinition(at index: Int, with newValue: MilestoneDefinition) {
        objectWillChange.send()
        guard let definitions = info?.milestoneDefinitions else { return }
        
        let oldInfo = info
        let currentEffort = (definitions.reduce(0) { $0 + $1.effort }) - definitions[index].effort
        
        if currentEffort + newValue.effort <= 100 {
            info?.milestoneDefinitions?[index] = newValue
            
            undoManager?.registerUndo(withTarget: self) { target in
                target.objectWillChange.send()
                target.info = oldInfo
            }
        }
    }
}
