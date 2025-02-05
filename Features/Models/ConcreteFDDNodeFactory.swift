import Foundation

class ConcreteFDDNodeFactory: FDDNodeFactory {
    func createNode(ofType type: NodeType, parent: FDDNode?) -> FDDNode {
        switch type {
        case .program:
            return Program(name: "New Program")
        case .project:
            return Project(name: "New Project")
        case .aspect:
            let aspect = Aspect(name: "New Aspect")
            let aspectInfo = AspectInfo()
            aspectInfo.undoManager = UndoManagerSingleton.shared.undoManager
            aspect.info = aspectInfo
            return aspect
        case .subject:
            return Subject(name: "New Subject")
        case .activity:
            return Activity(name: "New Activity")
        case .feature:
            let feature = Feature(name: "New Feature")
            
            if let aspect = parent?.getParent(ofType: Aspect.self),
               let definitions = aspect.info?.milestoneDefinitions {
                feature.milestones = definitions.map { definition in
                    Milestone(planned: Date(), definition: definition)
                }
            }
            if let project = parent?.getParent(ofType: Project.self),
               let firstWorkPackage = project.workPackages?.first {
                feature.workPackageId = firstWorkPackage.id
            }
            feature.parent = parent
            return feature
        }
    }
}
