import Foundation

extension FDDNode {
    static func decodePolymorphic(from data: Data) throws -> FDDNode {
        let decoder = JSONDecoder()
        
        // Print the raw JSON data for debugging
        if let jsonString = String(data: data, encoding: .utf8) {
            print("Raw JSON Data: \(jsonString)")
        }
        
        // Create a wrapper struct to decode only the `type` field
        struct TypeWrapper: Decodable {
            let type: String
        }
        
        // Decode the `type` field
        let typeWrapper = try decoder.decode(TypeWrapper.self, from: data)
        print("Decoded type: \(typeWrapper.type)")
        
        guard let type = NodeType(rawValue: typeWrapper.type) else {
            throw DecodingError.dataCorrupted(
                .init(codingPath: [], debugDescription: "Missing or invalid `type` field")
            )
        }
        
        // Use the appropriate subclass decoder based on the `type`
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
    }
}
