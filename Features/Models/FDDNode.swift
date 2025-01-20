import Foundation
import Combine

class FDDNode: ObservableObject, Identifiable, Hashable, Codable {
    let id: UUID
    @Published var isExpanded: Bool = true
    @Published var name: String
    @Published var children: [FDDNode] = []
    let type: NodeType
    weak var parent: FDDNode?
    var cachedProgress: Progress?
    var shouldRecalculateProgress = true
    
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
        guard shouldRecalculateProgress else {
            print("Using cached progress for node \(self.name).")
            return cachedProgress
        }

        print("Recalculating progress for node \(self.name).")
        let childProgress = children.compactMap { $0.calculateProgress() }
        
        guard !childProgress.isEmpty else {
            cachedProgress = nil
            print("No child progress for node \(self.name). Returning nil.")
            return nil
        }

        let totalEffort = childProgress.reduce(0) { $0 + ($1.total) }
        let completedEffort = childProgress.reduce(0) { $0 + ($1.completed) }

        cachedProgress = Progress(completed: completedEffort, total: totalEffort)
        shouldRecalculateProgress = false

        print("Calculated progress for node \(self.name): \(completedEffort)/\(totalEffort).")
        return cachedProgress
    }

    func invalidateProgress() {
        shouldRecalculateProgress = true
        print("Invalidating progress for node \(self.name).")
        objectWillChange.send() // Notify observers of this node
        notifyParent()
    }

    func notifyParent() {
        DispatchQueue.main.async { [weak self] in
            guard let self = self else { return }
            print("Notifying parent of node \(self.name).")
            self.parent?.invalidateProgress() // Invalidate parent's progress
            self.parent?.objectWillChange.send()
            print("Sent objectWillChange to parent \(self.parent?.name ?? "nil").")
            self.parent?.notifyParent()
        }
    }
    
    func queryFeatures() -> [Feature] {
        var allFeatures: [Feature] = []
        
        switch self.type {
        case .program:
            // Program will return a composite of all features in it's child projects
            for child in children {
                allFeatures.append(contentsOf: child.queryFeatures())
            }
            return allFeatures
        case .project:
            // Get all features from all child aspects, subjects, and activities.
            for child in children {
                allFeatures.append(contentsOf: child.queryFeatures())
            }
            return allFeatures
        case .aspect:
            for child in children {
               allFeatures.append(contentsOf: child.queryFeatures())
           }
           return allFeatures
        case .subject:
            // Get all features from child activities
            for child in children {
                allFeatures.append(contentsOf: child.queryFeatures())
            }
            return allFeatures
        case .activity:
            // Return the features array if it's not nil
            if let activity = self as? Activity, let features = activity.features {
                return features
            } else {
                return []
            }
            
        case .feature:
           // return just this feature
           if let feature = self as? Feature {
               return [feature]
           }
           return []
       }
   }
}

extension FDDNode {
    static func decodePolymorphic(from data: Data) throws -> FDDNode {
        let decoder = JSONDecoder()
        
        // Print the raw JSON data for debugging
//        if let jsonString = String(data: data, encoding: .utf8) {
//            print("Raw JSON Data: \(jsonString)")
//        }
        
        // Create a wrapper struct to decode only the `type` field
        struct TypeWrapper: Decodable {
            let type: String
        }
        
        // Decode the `type` field
        let typeWrapper = try decoder.decode(TypeWrapper.self, from: data)
//        print("Decoded type: \(typeWrapper.type)")
        
        guard let type = NodeType(rawValue: typeWrapper.type) else {
            throw DecodingError.dataCorrupted(
                .init(codingPath: [], debugDescription: "Missing or invalid `type` field")
            )
        }
        
        // Use the appropriate subclass decoder based on the `type`
        do {
            switch type {
            case .program:
                return try decoder.decode(Program.self, from: data)
            case .project:
                return try decoder.decode(Project.self, from: data)
            case .aspect:
                return try decoder.decode(Aspect.self, from: data)
            case .subject:
                return try decoder.decode(Subject.self, from: data)
            case .activity:
                return try decoder.decode(Activity.self, from: data)
            case .feature:
                return try decoder.decode(Feature.self, from: data)
            }
        } catch {
             print("Failed to decode node of type \(type): \(error)")
             throw error // Re-throw the error so that the document load will fail
        }
    }
}
