import Foundation
import Combine

class Feature: FDDNode {
    @Published var status: FeatureStatus {
        willSet {
            guard let undoManager = undoManager else { return }
            let oldValue = self.status
            undoManager.registerUndo(withTarget: self) { target in
                target.status = oldValue
            }
        }
    }
    @Published var displayOrder: Int? {
        willSet {
            guard let undoManager = undoManager else { return }
            let oldValue = self.displayOrder
             undoManager.registerUndo(withTarget: self) { target in
                 target.displayOrder = oldValue
             }
        }
    }
    @Published var initials: String? {
        willSet {
            guard let undoManager = undoManager else { return }
            let oldValue = self.initials
             undoManager.registerUndo(withTarget: self) { target in
                target.initials = oldValue
            }
        }
    }
    @Published var workPackageId: UUID? {
        willSet {
            guard let undoManager = undoManager else { return }
             let oldValue = self.workPackageId
            undoManager.registerUndo(withTarget: self) { target in
                target.workPackageId = oldValue
            }
        }
    }
     @Published var milestones: [Milestone]? {
           willSet {
                guard let undoManager = undoManager else { return }
                let oldValue = self.milestones
               undoManager.registerUndo(withTarget: self) { target in
                   target.milestones = oldValue
               }
           }
       }
    @Published var remarks: [Note]? {
        willSet {
             guard let undoManager = undoManager else { return }
            let oldValue = self.remarks
            undoManager.registerUndo(withTarget: self) { target in
               target.remarks = oldValue
            }
        }
    }
    var progress: Progress?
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
        case status
        case displayOrder
        case initials
        case workPackageId
        case milestones
        case remarks
        case progress
        case extensionElements
        case baseAttributes
    }

    required init(id: UUID = UUID(), name: String) {
        status = .notStarted
         displayOrder = nil
         initials = nil
         workPackageId = nil
         milestones = nil
         remarks = nil
         progress = nil
         extensionElements = nil
         baseAttributes = nil
        super.init(id: id, name: name, type: .feature)
    }

    init(
        id: UUID = UUID(),
        name: String,
        status: FeatureStatus = .notStarted,
        displayOrder: Int? = nil,
        initials: String? = nil,
        workPackageId: UUID? = nil,
        milestones: [Milestone]? = nil,
        remarks: [Note]? = nil,
        progress: Progress? = nil,
        extensionElements: [String: String]? = nil,
        baseAttributes: BaseAttributes? = nil
    ) {
        self.status = status
        self.displayOrder = displayOrder
        self.initials = initials
        self.workPackageId = workPackageId
        self.milestones = milestones
        self.remarks = remarks
        self.progress = progress
        self.extensionElements = extensionElements
        self.baseAttributes = baseAttributes
        super.init(id: id, name: name, type: .feature)
    }

    required init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        status = try container.decode(FeatureStatus.self, forKey: .status)
        displayOrder = try container.decodeIfPresent(Int.self, forKey: .displayOrder)
        initials = try container.decodeIfPresent(String.self, forKey: .initials)
        workPackageId = try container.decodeIfPresent(UUID.self, forKey: .workPackageId)
        milestones = try container.decodeIfPresent([Milestone].self, forKey: .milestones)
        remarks = try container.decodeIfPresent([Note].self, forKey: .remarks)
        progress = try container.decodeIfPresent(Progress.self, forKey: .progress)
        extensionElements = try container.decodeIfPresent([String: String].self, forKey: .extensionElements)
        baseAttributes = try container.decodeIfPresent(BaseAttributes.self, forKey: .baseAttributes)
        try super.init(from: decoder)
    }

    override func encode(to encoder: Encoder) throws {
        try super.encode(to: encoder)
        var container = encoder.container(keyedBy: CodingKeys.self)
        try container.encode(status, forKey: .status)
        try container.encodeIfPresent(displayOrder, forKey: .displayOrder)
        try container.encodeIfPresent(initials, forKey: .initials)
        try container.encodeIfPresent(workPackageId, forKey: .workPackageId)
        try container.encodeIfPresent(milestones, forKey: .milestones)
        try container.encodeIfPresent(remarks, forKey: .remarks)
        try container.encodeIfPresent(progress, forKey: .progress)
        try container.encodeIfPresent(extensionElements, forKey: .extensionElements)
        try container.encodeIfPresent(baseAttributes, forKey: .baseAttributes)
    }

    static func == (lhs: Feature, rhs: Feature) -> Bool {
        return lhs.id == rhs.id &&
               lhs.status == rhs.status &&
                lhs.displayOrder == rhs.displayOrder &&
               lhs.initials == rhs.initials &&
               lhs.workPackageId == rhs.workPackageId &&
               lhs.milestones == rhs.milestones &&
               lhs.remarks == rhs.remarks &&
               lhs.progress == rhs.progress &&
               lhs.extensionElements == rhs.extensionElements &&
               lhs.baseAttributes == rhs.baseAttributes
    }

    override func hash(into hasher: inout Hasher) {
        super.hash(into: &hasher)
        hasher.combine(status)
        hasher.combine(displayOrder)
        hasher.combine(initials)
        hasher.combine(workPackageId)
        hasher.combine(milestones)
        hasher.combine(remarks)
        hasher.combine(progress)
        hasher.combine(extensionElements)
        hasher.combine(baseAttributes)
    }

    func updateMilestones() {
        guard let aspect = findParentAspect(),
              let definitions = aspect.info?.milestoneDefinitions else {
           milestones = nil
           return
        }

        let updatedMilestones = definitions.compactMap { definition in
            milestones?.first(where: { $0.definition?.name == definition.name }) ?? Milestone(definition: definition)
        }
        DispatchQueue.main.async {
            self.milestones = updatedMilestones
        }
    }

    override func calculateProgress() -> Progress? {
          guard let aspect = findParentAspect(),
                let definitions = aspect.info?.milestoneDefinitions else {
              return nil
          }

          let completedEffort = (milestones ?? []).reduce(0) { total, milestone in
              if milestone.status == .complete,
                 let definition = definitions.first(where: { $0.name == milestone.definition?.name }) {
                  return total + definition.effort
              }
              return total
          }

          let totalEffort = definitions.reduce(0) { $0 + $1.effort }
        
        print("Calculated progress for feature \(name): \(completedEffort)/\(totalEffort).")
        return Progress(completed: completedEffort, total: totalEffort, milestones: milestones ?? [])
    }

    func markMilestoneComplete(at index: Int, isComplete: Bool) {
        guard let milestones = milestones, index < milestones.count else { return }
            
            let oldValue = milestones[index]
            milestones[index].status = isComplete ? .complete : .notstarted
            self.milestones = milestones
            
             self.undoManager?.registerUndo(withTarget: self) { target in
                 target.milestones?[index] = oldValue
                 target.invalidateProgress()
             }
             self.invalidateProgress()
    }
    
    var dueDate: Date {
        get {
            if let milestones = milestones, !milestones.isEmpty,
               let lastMilestone = milestones.last {
                return lastMilestone.planned ?? findActivityTargetDate()
            } else {
                return findActivityTargetDate()
            }
        }
        set {
            if milestones == nil || milestones!.isEmpty {
                if let activity = parent as? Activity {
                    activity.target = DateFormatter.iso8601.string(from: newValue)
                }
            } else {
                // Modify the last milestone directly
                if let milestones = milestones, !milestones.isEmpty {
                    milestones[milestones.count - 1].planned = newValue
                    self.milestones = milestones
                }
            }
        }
    }

    var isPastDue: Bool {
        return dueDate < Date()
    }

    private func findActivityTargetDate() -> Date {
        if let activity = parent as? Activity,
           let target = activity.target,
           let date = DateFormatter.iso8601.date(from: target) {
            return date
        } else {
            return Date()
        }
    }
    
    var parentActivity: Activity? {
        return parent as? Activity
    }
}
