import Foundation
import Combine

class FDDNode: ObservableObject, Identifiable, Hashable, Codable {
    let id: UUID
    @Published var isExpanded: Bool = true {
        willSet {
            guard let undoManager = undoManager else { return }
            let oldValue = self.isExpanded
            undoManager.registerUndo(withTarget: self) { target in
                target.isExpanded = oldValue
            }
        }
    }
    @Published var name: String {
        willSet {
             guard let undoManager = undoManager else { return }
             let oldValue = self.name
             undoManager.registerUndo(withTarget: self) { target in
                target.name = oldValue
            }
        }
    }
    @Published var children: [FDDNode] = []
    let type: NodeType
    weak var parent: FDDNode?
    weak var undoManager: UndoManager?
    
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
        print("Added child \(child.name) to parent \(self.name). Parent set correctly.")
    }
    
    func removeChild(_ child: FDDNode) {
        if let index = children.firstIndex(where: { $0.id == child.id }) {
            children.remove(at: index)
            child.parent = nil
            print("Removed child \(child.name) from parent \(self.name). Parent cleared.")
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
        let childProgress = children.compactMap { $0.calculateProgress() }

        guard !childProgress.isEmpty else {
            print("No child progress for node \(name). Returning nil.")
            return nil
        }

        let totalEffort = childProgress.reduce(0) { $0 + ($1.total) }
        let completedEffort = childProgress.reduce(0) { $0 + ($1.completed) }

        print("Calculated progress for node \(name): \(completedEffort)/\(totalEffort).")
        return Progress(completed: completedEffort, total: totalEffort)
    }

    func invalidateProgress() {
        print("Invalidating progress for node \(name).")
        notifyParent()
    }

    func notifyParent() {
        DispatchQueue.main.async { [weak self] in
            guard let self = self else { return }
            print("Notifying parent of node \(self.name).")
            self.parent?.invalidateProgress()
            self.parent?.objectWillChange.send()
            print("Sent objectWillChange to parent \(self.parent?.name ?? "nil").")
            self.parent?.notifyParent()
        }
    }
    
     func queryFeatures() -> [Feature] {
        children.flatMap { child in
            if let feature = child as? Feature {
                return [feature]
            } else {
                return child.queryFeatures()
            }
        }
    }
}
