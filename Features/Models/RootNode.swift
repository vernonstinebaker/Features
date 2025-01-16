import Foundation

enum RootNode: Codable {
    case program(Program)
    case project(Project)

    enum CodingKeys: String, CodingKey {
        case type
    }

    init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        let type = try container.decode(String.self, forKey: .type)

        switch type {
        case "Program":
            let program = try Program(from: decoder)
            self = .program(program)
        case "Project":
            let project = try Project(from: decoder)
            self = .project(project)
        default:
            throw DecodingError.dataCorruptedError(
                forKey: .type,
                in: container,
                debugDescription: "Invalid type: \(type)"
            )
        }
    }

    func encode(to encoder: Encoder) throws {
        switch self {
        case .program(let program):
            try program.encode(to: encoder)
        case .project(let project):
            try project.encode(to: encoder)
        }
    }
}
