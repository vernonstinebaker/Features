import Foundation
import Combine

class Aspect: FDDNode {
    @UndoablePublished var info: AspectInfo? {
        didSet {
            if let definitions = info?.milestoneDefinitions {
                updateFeatureMilestones(with: definitions)
            }
        }
    }
    
    @Published var subjects: [Subject] = []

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
        super.init(id: id, name: name, type: .aspect)
    }

    init(
        id: UUID = UUID(),
        name: String,
        info: AspectInfo? = nil,
        subjects: [Subject] = [],
        progress: Progress? = nil
    ) {
        self.info = info
        self.subjects = subjects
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
        try super.init(from: decoder)
    }

    override func encode(to encoder: Encoder) throws {
        try super.encode(to: encoder)
        var container = encoder.container(keyedBy: CodingKeys.self)
        try container.encodeIfPresent(info, forKey: .info)
        try container.encodeIfPresent(subjects, forKey: .subjects)
    }

    static func == (lhs: Aspect, rhs: Aspect) -> Bool {
        return lhs.id == rhs.id &&
               lhs.info == rhs.info &&
               lhs.subjects == rhs.subjects
    }

    override func hash(into hasher: inout Hasher) {
        super.hash(into: &hasher)
        hasher.combine(info)
        hasher.combine(subjects)
    }
    
    private func updateFeatureMilestones(with definitions: [MilestoneDefinition]) {
            let features = getChildren(ofType: .feature) as? [Feature] ?? []
            for feature in features {
                if feature.milestones == nil {
                    feature.milestones = definitions.map { definition in
                        Milestone(planned: Date(), definition: definition)
                    }
                } else {
                    var updatedMilestones = feature.milestones ?? []
                    
                    for definition in definitions {
                        if !updatedMilestones.contains(where: { $0.definition?.id == definition.id }) {
                            updatedMilestones.append(Milestone(planned: Date(), definition: definition))
                        }
                    }
                    
                    updatedMilestones.removeAll { milestone in
                        !definitions.contains(where: { $0.id == milestone.definition?.id })
                    }
                    
                    feature.milestones = updatedMilestones
                }
            }
        }
}
