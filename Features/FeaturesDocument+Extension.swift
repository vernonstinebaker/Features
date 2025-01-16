import Foundation

extension FeaturesDocument {
    func addChild(to parent: FDDNode, ofType childType: NodeType) {
        let newNode: FDDNode
        switch childType {
        case .program:
            newNode = Program(name: "New Program")
        case .project:
            newNode = Project(name: "New Project")
        case .aspect:
            newNode = Aspect(name: "New Aspect")
        case .subject:
            newNode = Subject(name: "New Subject")
        case .activity:
            newNode = Activity(name: "New Activity")
        case .feature:
            newNode = Feature(name: "New Feature")
        }
        parent.children.append(newNode)
    }
}
