import Foundation
import Combine

class FDDNode: ObservableObject, Identifiable, Hashable, Codable {
    let id: UUID
    @Published var progress: Progress? {
        willSet {
            guard let undoManager = undoManager else { return }
            let oldValue = self.progress
            undoManager.registerUndo(withTarget: self) { target in
                target.progress = oldValue
            }
        }
    }
    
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
    
    private var cancellables: Set<AnyCancellable> = []
    
    init(id: UUID = UUID(), name: String, type: NodeType, children: [FDDNode] = []) {
        self.id = id
        self.name = name
        self.type = type
        self.children = children
        // Set the parent of each child
        for child in children {
            child.parent = self
            setupChildSubscriber(child)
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
        hasher.combine(progress)
    }
    
    enum CodingKeys: String, CodingKey {
        case id
        case name
        case type
        case children
        case _nodeProgress
    }
    
    required init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        id = try container.decode(UUID.self, forKey: .id)
        name = try container.decode(String.self, forKey: .name)
        type = try container.decode(NodeType.self, forKey: .type)
        children = try container.decode([FDDNode].self, forKey: .children)
        progress = try container.decodeIfPresent(Progress.self, forKey: ._nodeProgress)
        // Set the parent of each child
        for child in children {
            child.parent = self
             setupChildSubscriber(child)
        }
    }
    
    func encode(to encoder: Encoder) throws {
        var container = encoder.container(keyedBy: CodingKeys.self)
        try container.encode(id, forKey: .id)
        try container.encode(name, forKey: .name)
        try container.encode(type, forKey: .type)
        try container.encode(children, forKey: .children)
        try container.encodeIfPresent(progress, forKey: ._nodeProgress)
    }
    
    func addChild(_ child: FDDNode) {
        child.parent = self
        children.append(child)
        setupChildSubscriber(child)
        calculateProgress()
    }
    
    private func setupChildSubscriber(_ child: FDDNode) {
        child.$progress
            .sink { [weak self] progress in
                self?.calculateProgress()
                self?.propagateProgress()
            }
            .store(in: &cancellables)
    }
    
    func removeChild(_ child: FDDNode) {
        if let index = children.firstIndex(where: { $0.id == child.id }) {
            children.remove(at: index)
            child.parent = nil
            calculateProgress()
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
    
    
    func queryFeatures() -> [Feature] {
        children.flatMap { child in
            if let feature = child as? Feature {
                return [feature]
            } else {
                return child.queryFeatures()
            }
        }
    }
    
    func calculateProgress()  {
            
            let childProgress = children.compactMap { $0.progress }
                
            guard !childProgress.isEmpty else {
                progress = nil
                return
            }
            
            let totalPercentage = childProgress.reduce(0) { total, progress in
                total + progress.completed
            }

             let milestones = childProgress.flatMap( {$0.milestones ?? []})
            let newProgress = Progress(completed: totalPercentage, milestones: milestones)

             progress = newProgress
         }
    
    func propagateProgress() {
        parent?.calculateProgress()
        parent?.propagateProgress()
    }
}
