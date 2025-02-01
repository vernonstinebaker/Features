import Foundation
import SwiftUI
import Combine

class Activity: FDDNode {
    @UndoablePublished var status: FeatureStatus
    @UndoablePublished var features: [Feature]?
    @UndoablePublished var target: String?
    @UndoablePublished var initials: String?

    enum CodingKeys: String, CodingKey {
        case status
        case features
        case progress
        case extensionElements
        case baseAttributes
        case target
        case initials
    }

    required init(id: UUID = UUID(), name: String) {
        status = .notStarted
        features = nil
        target = nil
        initials = nil
        super.init(id: id, name: name, type: .activity)
    }

    init(
        id: UUID = UUID(),
        name: String,
        status: FeatureStatus = .notStarted,
        features: [Feature]? = nil,
        target: String? = nil,
        initials: String? = nil
    ) {
        self.status = status
        self.features = features
        self.target = target
        self.initials = initials // Initialize initials
        super.init(id: id, name: name, type: .activity)
    }

    override var children: [FDDNode] {
        get { features ?? [] }
        set { features = newValue as? [Feature] }
    }

    required init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        status = try container.decode(FeatureStatus.self, forKey: .status)
        features = try container.decodeIfPresent([Feature].self, forKey: .features)
        target = try container.decodeIfPresent(String.self, forKey: .target)
        initials = try container.decodeIfPresent(String.self, forKey: .initials)
        try super.init(from: decoder)
    }

    override func encode(to encoder: Encoder) throws {
        try super.encode(to: encoder)
        var container = encoder.container(keyedBy: CodingKeys.self)
        try container.encode(status, forKey: .status)
        try container.encodeIfPresent(features, forKey: .features)
        try container.encodeIfPresent(target, forKey: .target)
        try container.encodeIfPresent(initials, forKey: .initials)
    }

    static func == (lhs: Activity, rhs: Activity) -> Bool {
        return lhs.id == rhs.id &&
        lhs.status == rhs.status &&
        lhs.features == rhs.features &&
        lhs.target == rhs.target &&
        lhs.initials == rhs.initials // Compare initials
    }

    override func hash(into hasher: inout Hasher) {
        super.hash(into: &hasher)
        hasher.combine(status)
        hasher.combine(features)
        hasher.combine(target)
        hasher.combine(initials) // Hash initials
    }
    
    func renumberFeatures() {
           features?.enumerated().forEach { $1.displayOrder = $0 }
    }
    
}
