import Foundation
import Combine

class Feature: FDDNode {
    @Published var status: FeatureStatus
    @Published var seq: Int
    @Published var displayOrder: Int?
    @Published var initials: String?
    @Published var workPackageId: UUID?
    @Published var milestones: [Milestone]?
    @Published var remarks: [Note]?
    var progress: Progress?
    @Published var extensionElements: [String: String]?
    @Published var baseAttributes: BaseAttributes?

    enum CodingKeys: String, CodingKey {
        case status
        case seq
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
        self.status = .notStarted
        self.seq = 0
        self.displayOrder = nil
        self.initials = nil
        self.workPackageId = nil
        self.milestones = nil
        self.remarks = nil
        self.progress = nil
        self.extensionElements = nil
        self.baseAttributes = nil
        super.init(id: id, name: name, type: .feature)
    }

    init(
        id: UUID = UUID(),
        name: String,
        status: FeatureStatus = .notStarted,
        seq: Int = 0,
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
        self.seq = seq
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
        seq = try container.decode(Int.self, forKey: .seq)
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
        try container.encode(seq, forKey: .seq)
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
               lhs.seq == rhs.seq &&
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
        hasher.combine(seq)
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
            DispatchQueue.main.async {
                self.milestones = nil
            }
            return
        }

        var updatedMilestones = milestones ?? []
        for definition in definitions {
            if !updatedMilestones.contains(where: { $0.definition?.name == definition.name }) {
                updatedMilestones.append(Milestone(definition: definition))
            }
        }

        // Defer the state change to avoid publishing during view updates
        DispatchQueue.main.async {
            self.milestones = updatedMilestones
            self.shouldRecalculateProgress = true
        }
    }

    override func calculateProgress() -> Progress? {
        guard shouldRecalculateProgress else {
            return cachedProgress
        }

        guard let aspect = findParentAspect(),
              let definitions = aspect.info?.milestoneDefinitions else {
            cachedProgress = nil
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
        cachedProgress = Progress(completed: completedEffort, total: totalEffort, milestones: milestones ?? [])
        shouldRecalculateProgress = false

        return cachedProgress
    }

    func markMilestoneComplete(at index: Int, isComplete: Bool) {
        DispatchQueue.main.async {
            guard var milestones = self.milestones, index < milestones.count else { return }
            milestones[index].status = isComplete ? .complete : .notstarted
            self.milestones = milestones
            self.shouldRecalculateProgress = true
            self.propagateProgressUpdate()
        }
    }

    private func propagateProgressUpdate() {
        invalidateProgress()
    }
}
