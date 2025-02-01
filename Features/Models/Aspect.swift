import Foundation
import Combine

class Aspect: FDDNode {
    @UndoablePublished var info: AspectInfo?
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
}
