import Foundation
import SwiftUI

class Activity: FDDNode {
    @Published var status: FeatureStatus {
        willSet {
            guard let undoManager = undoManager else { return }
            let oldValue = self.status
            undoManager.registerUndo(withTarget: self) { target in
                target.status = oldValue
            }
        }
    }
    @Published var features: [Feature]? {
         willSet {
             guard let undoManager = undoManager else { return }
             let oldValue = self.features
             undoManager.registerUndo(withTarget: self) { target in
                target.features = oldValue
             }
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
    @Published var target: String? {
        willSet {
            guard let undoManager = undoManager else { return }
            let oldValue = self.target
             undoManager.registerUndo(withTarget: self) { target in
                target.target = oldValue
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
        progress = nil
        extensionElements = nil
        baseAttributes = nil
        target = nil
        initials = nil
        super.init(id: id, name: name, type: .activity)
    }

    init(
        id: UUID = UUID(),
        name: String,
        status: FeatureStatus = .notStarted,
        features: [Feature]? = nil,
        progress: Progress? = nil,
        extensionElements: [String: String]? = nil,
        baseAttributes: BaseAttributes? = nil,
        target: String? = nil,
        initials: String? = nil
    ) {
        self.status = status
        self.features = features
        self.progress = progress
        self.extensionElements = extensionElements
        self.baseAttributes = baseAttributes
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
        progress = try container.decodeIfPresent(Progress.self, forKey: .progress)
        extensionElements = try container.decodeIfPresent([String: String].self, forKey: .extensionElements)
        baseAttributes = try container.decodeIfPresent(BaseAttributes.self, forKey: .baseAttributes)
        target = try container.decodeIfPresent(String.self, forKey: .target)
        initials = try container.decodeIfPresent(String.self, forKey: .initials)
        try super.init(from: decoder)
    }

    override func encode(to encoder: Encoder) throws {
        try super.encode(to: encoder)
        var container = encoder.container(keyedBy: CodingKeys.self)
        try container.encode(status, forKey: .status)
        try container.encodeIfPresent(features, forKey: .features)
        try container.encodeIfPresent(progress, forKey: .progress)
        try container.encodeIfPresent(extensionElements, forKey: .extensionElements)
        try container.encodeIfPresent(baseAttributes, forKey: .baseAttributes)
        try container.encodeIfPresent(target, forKey: .target)
        try container.encodeIfPresent(initials, forKey: .initials)
    }

    static func == (lhs: Activity, rhs: Activity) -> Bool {
        return lhs.id == rhs.id &&
        lhs.status == rhs.status &&
        lhs.features == rhs.features &&
        lhs.progress == rhs.progress &&
        lhs.extensionElements == rhs.extensionElements &&
        lhs.baseAttributes == rhs.baseAttributes &&
        lhs.target == rhs.target &&
        lhs.initials == rhs.initials // Compare initials
    }

    override func hash(into hasher: inout Hasher) {
        super.hash(into: &hasher)
        hasher.combine(status)
        hasher.combine(features)
        hasher.combine(progress)
        hasher.combine(extensionElements)
        hasher.combine(baseAttributes)
        hasher.combine(target)
        hasher.combine(initials) // Hash initials
    }
    
    func renumberFeatures() {
           features?.enumerated().forEach { $1.displayOrder = $0 }
    }
}
