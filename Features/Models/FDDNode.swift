import Foundation
import Combine

class FDDNode: ObservableObject, Identifiable, Hashable, Codable {
    let id: UUID
    @Published var isExpanded: Bool = true
    @Published var name: String
    @Published var children: [FDDNode] = []
    let type: NodeType
    weak var parent: FDDNode?

    init(id: UUID = UUID(), name: String, type: NodeType, children: [FDDNode] = []) {
        self.id = id
        self.name = name
        self.type = type
        self.children = children
        // Set the parent of each child
        for child in children {
            child.parent = self
        }
    }

    var allowedChildTypes: [NodeType] {
        return type.allowedChildTypes
    }

    static func == (lhs: FDDNode, rhs: FDDNode) -> Bool {
        return lhs.id == rhs.id &&
               lhs.name == rhs.name &&
               lhs.type == rhs.type &&
               lhs.children == rhs.children
    }

    func hash(into hasher: inout Hasher) {
        hasher.combine(id)
        hasher.combine(name)
        hasher.combine(type)
        hasher.combine(children)
    }

    enum CodingKeys: String, CodingKey {
        case id
        case name
        case type
        case children
    }

    required init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        id = try container.decode(UUID.self, forKey: .id)
        name = try container.decode(String.self, forKey: .name)
        type = try container.decode(NodeType.self, forKey: .type)
        children = try container.decode([FDDNode].self, forKey: .children)
        // Set the parent of each child
        for child in children {
            child.parent = self
        }
    }

    func encode(to encoder: Encoder) throws {
        var container = encoder.container(keyedBy: CodingKeys.self)
        try container.encode(id, forKey: .id)
        try container.encode(name, forKey: .name)
        try container.encode(type, forKey: .type)
        try container.encode(children, forKey: .children)
    }

    func addChild(_ child: FDDNode) {
        child.parent = self
        children.append(child)
    }

    func removeChild(_ child: FDDNode) {
        if let index = children.firstIndex(where: { $0.id == child.id }) {
            children.remove(at: index)
            child.parent = nil
        }
    }

    func findParentProject() -> Project? {
        var currentNode: FDDNode? = self
        while let parent = currentNode?.parent {
            if let project = parent as? Project {
                return project
            }
            currentNode = parent
        }
        return nil
    }

    func findParentAspect() -> Aspect? {
        var currentNode: FDDNode? = self
        while let parent = currentNode?.parent {
            if let aspect = parent as? Aspect {
                return aspect
            }
            currentNode = parent
        }
        return nil
    }
    
    func calculateProgress() -> Progress? {
           let childFeatures = children.compactMap { $0 as? Feature }
           guard !childFeatures.isEmpty else { return nil }

           let totalEffort = childFeatures.reduce(0) { $0 + ($1.calculateProgress()?.total ?? 0) }
           let completedEffort = childFeatures.reduce(0) { $0 + ($1.calculateProgress()?.completed ?? 0) }

           return Progress(completed: completedEffort, total: totalEffort)
    }
}
