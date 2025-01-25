import Foundation
import SwiftUI

class Program: FDDNode {
    @Published var projects: [Project] {
        willSet {
             guard let undoManager = undoManager else { return }
             let oldValue = self.projects
             undoManager.registerUndo(withTarget: self) { target in
                target.projects = oldValue
             }
        }
    }

    enum CodingKeys: String, CodingKey {
        case id
        case name
        case projects
    }

    required init(id: UUID = UUID(), name: String) {
        projects = []
        super.init(id: id, name: name, type: .program)
    }

    init(id: UUID = UUID(), name: String, projects: [Project] = []) {
        self.projects = projects
        super.init(id: id, name: name, type: .program)
    }
    
    override var children: [FDDNode] {
        get { projects }
        set { projects = newValue as? [Project] ?? [] }
    }

    required init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        projects = try container.decode([Project].self, forKey: .projects)
        try super.init(from: decoder)
    }

    override func encode(to encoder: Encoder) throws {
        try super.encode(to: encoder)
        var container = encoder.container(keyedBy: CodingKeys.self)
        try container.encode(projects, forKey: .projects)
    }

    static func == (lhs: Program, rhs: Program) -> Bool {
        return lhs.id == rhs.id && lhs.projects == rhs.projects
    }

    override func hash(into hasher: inout Hasher) {
        super.hash(into: &hasher)
        hasher.combine(projects)
    }
}
