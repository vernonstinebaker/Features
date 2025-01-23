import Foundation

extension FDDNode {
    static func decodePolymorphic(from data: Data) throws -> FDDNode {
        let decoder = JSONDecoder()
        
        // Create a wrapper struct to decode only the `type` field
        struct TypeWrapper: Decodable {
            let type: String
        }
        
        // Decode the `type` field
        let typeWrapper = try decoder.decode(TypeWrapper.self, from: data)
        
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

extension FDDNode {
    var pathDescription: String {
        var pathComponents: [String] = []
        var currentNode: FDDNode? = self
        while let node = currentNode {
            pathComponents.append(node.name)
            currentNode = node.parent
        }
        return pathComponents.reversed().joined(separator: " → ")
    }
    
    func queryNodes<T: FDDNode>(ofType type: NodeType) -> [T] {
        children.flatMap { child -> [T] in
            var matches = [T]()
            if child.type == type, let match = child as? T {
                matches.append(match)
            }
            return matches + child.queryNodes(ofType: type)
        }
    }
}
