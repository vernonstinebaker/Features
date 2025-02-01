import Foundation
import Combine

class Aspect: FDDNode {
    @UndoablePublished var info: AspectInfo?
    @UndoablePublished var extensionElements: [String: String]?
    @UndoablePublished var baseAttributes: BaseAttributes?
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
        extensionElements = try container.decodeIfPresent([String: String].self, forKey: .extensionElements)
        baseAttributes = try container.decodeIfPresent(BaseAttributes.self, forKey: .baseAttributes)
        try super.init(from: decoder)
    }

    override func encode(to encoder: Encoder) throws {
        try super.encode(to: encoder)
        var container = encoder.container(keyedBy: CodingKeys.self)
        try container.encodeIfPresent(info, forKey: .info)
        try container.encodeIfPresent(subjects, forKey: .subjects)
        try container.encodeIfPresent(extensionElements, forKey: .extensionElements)
        try container.encodeIfPresent(baseAttributes, forKey: .baseAttributes)
    }

    static func == (lhs: Aspect, rhs: Aspect) -> Bool {
        return lhs.id == rhs.id &&
               lhs.info == rhs.info &&
               lhs.subjects == rhs.subjects &&
               lhs.extensionElements == rhs.extensionElements &&
               lhs.baseAttributes == rhs.baseAttributes
    }

    override func hash(into hasher: inout Hasher) {
        super.hash(into: &hasher)
        hasher.combine(info)
        hasher.combine(subjects)
        hasher.combine(extensionElements)
        hasher.combine(baseAttributes)
    }
}
