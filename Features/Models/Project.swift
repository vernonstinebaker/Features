import Foundation
import Combine

class Project: FDDNode {
    @Published var aspects: [Aspect] {
        willSet {
            guard let undoManager = undoManager else { return }
            let oldValue = self.aspects
            undoManager.registerUndo(withTarget: self) { target in
                target.aspects = oldValue
            }
        }
    }
    @Published var workPackages: [WorkPackage]? {
        willSet {
            guard let undoManager = undoManager else { return }
            let oldValue = self.workPackages
            undoManager.registerUndo(withTarget: self) { target in
                target.workPackages = oldValue
            }
        }
    }

    enum CodingKeys: String, CodingKey {
        case id, name, aspects, workPackages
    }

    required init(id: UUID = UUID(), name: String) {
        self.aspects = []
        self.workPackages = nil
        super.init(id: id, name: name, type: .project)
    }

    init(id: UUID = UUID(), name: String, aspects: [Aspect] = [], workPackages: [WorkPackage]? = nil) {
        self.aspects = aspects
        self.workPackages = workPackages
        super.init(id: id, name: name, type: .project)
    }
    
    required init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        aspects = try container.decode([Aspect].self, forKey: .aspects)
        workPackages = try container.decodeIfPresent([WorkPackage].self, forKey: .workPackages)
        try super.init(from: decoder)
    }

    override func encode(to encoder: Encoder) throws {
        try super.encode(to: encoder)
        var container = encoder.container(keyedBy: CodingKeys.self)
        try container.encode(aspects, forKey: .aspects)
        try container.encodeIfPresent(workPackages, forKey: .workPackages)
    }

    override var children: [FDDNode] {
        get { aspects }
        set { aspects = newValue as? [Aspect] ?? [] }
    }

    static func == (lhs: Project, rhs: Project) -> Bool {
        return lhs.id == rhs.id &&
        lhs.aspects == rhs.aspects &&
        lhs.workPackages == rhs.workPackages
    }

    override func hash(into hasher: inout Hasher) {
        super.hash(into: &hasher)
        hasher.combine(aspects)
        hasher.combine(workPackages)
    }

    func addWorkPackage(_ workPackage: WorkPackage) {
        let oldWorkPackages = workPackages
        
        if workPackages == nil {
            workPackages = []
        }
        workPackages?.append(workPackage)
        
        undoManager?.registerUndo(withTarget: self) { target in
            target.workPackages = oldWorkPackages
        }
    }

    func deleteWorkPackage(at index: Int) {
        guard let workPackages = workPackages else { return }
        let oldWorkPackages = workPackages
        
        self.workPackages?.remove(at: index)
        
        undoManager?.registerUndo(withTarget: self) { target in
            target.workPackages = oldWorkPackages
        }
    }

    func queryActivities() -> [Activity] {
        aspects.flatMap { aspect in
            (aspect.subjects).flatMap { subject in
                (subject.activities ?? []).compactMap { $0 }
            }
        }
    }
}
