import Foundation
import Combine

class FDDNode: ObservableObject, Identifiable, Hashable, Codable {
    let id: UUID
    @Published var _nodeProgress: Progress? {
        willSet {
            guard let undoManager = undoManager else { return }
            let oldValue = self._nodeProgress
            undoManager.registerUndo(withTarget: self) { target in
                target._nodeProgress = oldValue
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
        hasher.combine(_nodeProgress)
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
        _nodeProgress = try container.decodeIfPresent(Progress.self, forKey: ._nodeProgress)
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
        try container.encodeIfPresent(_nodeProgress, forKey: ._nodeProgress)
    }
    
    func addChild(_ child: FDDNode) {
        child.parent = self
        children.append(child)
        setupChildSubscriber(child)
        recalculateProgress()
    }
    
    private func setupChildSubscriber(_ child: FDDNode) {
        child.$_nodeProgress
            .sink { [weak self] progress in
                self?.recalculateProgress()
                self?.propagateProgress()
            }
            .store(in: &cancellables)
    }
    
    func removeChild(_ child: FDDNode) {
        if let index = children.firstIndex(where: { $0.id == child.id }) {
            children.remove(at: index)
            child.parent = nil
            recalculateProgress()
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
    
    func recalculateProgress()  {
            
            let childProgress = children.compactMap { $0._nodeProgress }
                
            guard !childProgress.isEmpty else {
                _nodeProgress = nil
                return
            }
            
            let totalPercentage = childProgress.reduce(0) { total, progress in
                total + progress.completed
            }

             let milestones = childProgress.flatMap( {$0.milestones ?? []})
            let newProgress = Progress(completed: totalPercentage, milestones: milestones)

             _nodeProgress = newProgress
         }
    
    func propagateProgress() {
        parent?.recalculateProgress()
        parent?.propagateProgress()
    }
}
