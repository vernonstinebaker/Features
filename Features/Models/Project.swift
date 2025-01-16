import Foundation
import SwiftUI

class Project: FDDNode {
    var aspects: [Aspect]
    var workPackages: [WorkPackage]?
    var features: [Feature]?

    enum CodingKeys: String, CodingKey {
        case id
        case name
        case aspects
        case workPackages
        case features
    }

    required init(id: UUID = UUID(), name: String) {
        self.aspects = []
        self.workPackages = nil // Initialize as nil since it's optional
        self.features = nil // Initialize as nil since it's optional
        super.init(id: id, name: name, type: .project)
    }

    init(id: UUID = UUID(), name: String, aspects: [Aspect] = [], workPackages: [WorkPackage]? = nil, features: [Feature]? = nil) {
        self.aspects = aspects
        self.workPackages = workPackages
        self.features = features
        super.init(id: id, name: name, type: .project)
    }
    
    override var children: [FDDNode] {
        get { aspects }
        set { aspects = newValue as? [Aspect] ?? [] }
    }

    required init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        aspects = try container.decode([Aspect].self, forKey: .aspects)
        workPackages = try container.decodeIfPresent([WorkPackage].self, forKey: .workPackages) // Use decodeIfPresent
        features = try container.decodeIfPresent([Feature].self, forKey: .features) // Use decodeIfPresent
        try super.init(from: decoder)
    }

    override func encode(to encoder: Encoder) throws {
        try super.encode(to: encoder)
        var container = encoder.container(keyedBy: CodingKeys.self)
        try container.encode(aspects, forKey: .aspects)
        try container.encodeIfPresent(workPackages, forKey: .workPackages) // Use encodeIfPresent
        try container.encodeIfPresent(features, forKey: .features) // Use encodeIfPresent
    }

    // Conform to Equatable
    static func == (lhs: Project, rhs: Project) -> Bool {
        return lhs.id == rhs.id &&
        lhs.aspects == rhs.aspects &&
        lhs.workPackages == rhs.workPackages &&
        lhs.features == rhs.features
    }

    // Conform to Hashable
    override func hash(into hasher: inout Hasher) {
        super.hash(into: &hasher)
        hasher.combine(aspects)
        hasher.combine(workPackages)
        hasher.combine(features)
    }

    // Helper methods to notify observers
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
        features?.append(feature)
    }

    func deleteFeature(at index: Int) {
        objectWillChange.send()
        features?.remove(at: index)
    }
}
