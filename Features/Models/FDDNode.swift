import Foundation
import SwiftUI
import Combine

class FDDNode: ObservableObject, Identifiable, Hashable, Codable {
    let id: UUID
    @UndoablePublished var isExpanded: Bool = true
    @UndoablePublished var progress: Progress? {
        didSet {
            DispatchQueue.main.async {
                self.objectWillChange.send()
            }
        }
    }
    @UndoablePublished var name: String {
        willSet {
            objectWillChange.send()
        }
    }
    @Published var children: [FDDNode] = [] {
        willSet {
           for child in newValue {
               child.parent = self
               setupChildSubscriber(child)
           }
       }
        didSet {
            objectWillChange.send()
             calculateProgress()
        }
    }
    
    let type: NodeType
    weak var parent: FDDNode?
    
    private var cancellables: Set<AnyCancellable> = []
    
    init(id: UUID = UUID(), name: String, type: NodeType, children: [FDDNode] = []) {
        self.id = id
        self.name = name
        self.type = type
        self.children = children
        for child in children {
            child.parent = self
            setupChildSubscriber(child)
        }
        
        $name.sink { [weak self] _ in
            self?.objectWillChange.send()
        }
        .store(in: &cancellables)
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
        child.objectWillChange
            .sink { [weak self] _ in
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
    
    func getParent<T: FDDNode>(ofType type: T.Type) -> T? {
        var currentNode: FDDNode? = self
        while let parent = currentNode?.parent {
            if let typedParent = parent as? T {
                return typedParent
            }
            currentNode = parent
        }
        return nil
    }

    func getChildren<T: FDDNode>(ofType type: NodeType) -> [T] {
        children.flatMap { child -> [T] in
            var matches = [T]()
            if child.type == type, let match = child as? T {
                matches.append(match)
            }
            return matches + child.getChildren(ofType: type)
        }
    }
    
    private var isCalculatingProgress = false

    func calculateProgress() {
        if !Thread.isMainThread {
            DispatchQueue.main.async { [weak self] in
                self?.calculateProgress()
            }
            return
        }

        if isCalculatingProgress { return }
        isCalculatingProgress = true
        defer { isCalculatingProgress = false }

        let snapshot = children
        let childProgress = snapshot.compactMap { $0.progress }
        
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
