import Foundation
import Combine

class Project: FDDNode {
    @Published var aspects: [Aspect]
    @Published var workPackages: [WorkPackage]?
    @Published var features: [Feature]?

    enum CodingKeys: String, CodingKey {
        case id, name, aspects, workPackages, features
    }

    required init(id: UUID = UUID(), name: String) {
        self.aspects = []
        self.workPackages = nil
        self.features = nil
        super.init(id: id, name: name, type: .project)
    }

    init(id: UUID = UUID(), name: String, aspects: [Aspect] = [], workPackages: [WorkPackage]? = nil, features: [Feature]? = nil) {
        self.aspects = aspects
        self.workPackages = workPackages
        self.features = features
        super.init(id: id, name: name, type: .project)
    }
    
    required init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        aspects = try container.decode([Aspect].self, forKey: .aspects)
        workPackages = try container.decodeIfPresent([WorkPackage].self, forKey: .workPackages)
        features = try container.decodeIfPresent([Feature].self, forKey: .features)
        try super.init(from: decoder)
    }

    override func encode(to encoder: Encoder) throws {
        try super.encode(to: encoder)
        var container = encoder.container(keyedBy: CodingKeys.self)
        try container.encode(aspects, forKey: .aspects)
        try container.encodeIfPresent(workPackages, forKey: .workPackages)
        try container.encodeIfPresent(features, forKey: .features)
    }

    override var children: [FDDNode] {
        get { aspects }
        set { aspects = newValue as? [Aspect] ?? [] }
    }

    static func == (lhs: Project, rhs: Project) -> Bool {
        return lhs.id == rhs.id &&
        lhs.aspects == rhs.aspects &&
        lhs.workPackages == rhs.workPackages &&
        lhs.features == rhs.features
    }

    override func hash(into hasher: inout Hasher) {
        super.hash(into: &hasher)
        hasher.combine(aspects)
        hasher.combine(workPackages)
        hasher.combine(features)
    }

    func addWorkPackage(_ workPackage: WorkPackage) {
        objectWillChange.send()
        if workPackages == nil {
            workPackages = []
        }
        workPackages?.append(workPackage)
    }

    func deleteWorkPackage(at index: Int) {
        objectWillChange.send()
        workPackages?.remove(at: index)
    }

    func addFeature(_ feature: Feature) {
        objectWillChange.send()
        if features == nil {
            features = []
        }
        feature.displayOrder = features?.count ?? 0
        features?.append(feature)
    }

    func deleteFeature(at index: Int) {
        objectWillChange.send()
        features?.remove(at: index)
    }

    // New functionality
    func renumberDisplayOrders() {
        objectWillChange.send()
        features?.enumerated().forEach { $1.displayOrder = $0 }
    }

    func queryActivities() -> [Activity] {
        aspects.flatMap { aspect in
            (aspect.subjects).flatMap { subject in
                (subject.activities ?? []).compactMap { $0 }
            }
        }
    }
}
