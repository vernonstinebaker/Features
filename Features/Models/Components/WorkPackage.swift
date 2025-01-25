import Foundation
import SwiftUI
import Combine

class WorkPackage: Codable, Identifiable, ObservableObject, Equatable, Hashable {
    @Published var name: String {
        willSet {
             guard let undoManager = undoManager else { return }
             let oldValue = self.name
             undoManager.registerUndo(withTarget: self) { target in
                target.name = oldValue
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
    var featureSeqs: [UUID]
    @Published var progress: Progress? {
           willSet {
               guard let undoManager = undoManager else { return }
              let oldValue = self.progress
             undoManager.registerUndo(withTarget: self) { target in
                 target.progress = oldValue
              }
         }
    }
    let id: UUID
    
    weak var undoManager: UndoManager?

    enum CodingKeys: String, CodingKey {
        case name, initials, featureSeqs, progress, id
    }

    init(
        name: String,
        initials: String? = nil,
        featureSeqs: [UUID],
        id: UUID = UUID(),
        progress: Progress? = nil
    ) {
        self.name = name
        self.initials = initials
        self.featureSeqs = featureSeqs
        self.id = id
        self.progress = progress
    }

    // Conform to Decodable
    required init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        name = try container.decode(String.self, forKey: .name)
        initials = try container.decodeIfPresent(String.self, forKey: .initials)
        featureSeqs = try container.decode([UUID].self, forKey: .featureSeqs)
        progress = try container.decodeIfPresent(Progress.self, forKey: .progress)
        id = try container.decode(UUID.self, forKey: .id)
    }

    // Conform to Encodable
    func encode(to encoder: Encoder) throws {
        var container = encoder.container(keyedBy: CodingKeys.self)
        try container.encode(name, forKey: .name)
        try container.encodeIfPresent(initials, forKey: .initials)
        try container.encode(featureSeqs, forKey: .featureSeqs)
        try container.encodeIfPresent(progress, forKey: .progress)
        try container.encode(id, forKey: .id)
    }

    // Conform to Equatable
    static func == (lhs: WorkPackage, rhs: WorkPackage) -> Bool {
        return lhs.id == rhs.id &&
        lhs.name == rhs.name &&
        lhs.initials == rhs.initials &&
        lhs.featureSeqs == rhs.featureSeqs &&
        lhs.progress == rhs.progress
    }

    // Conform to Hashable
    func hash(into hasher: inout Hasher) {
        hasher.combine(id)
        hasher.combine(name)
        hasher.combine(initials)
        hasher.combine(featureSeqs)
        hasher.combine(progress)
    }
}
