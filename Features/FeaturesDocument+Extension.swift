import Foundation

extension FeaturesDocument {
    func addChild(to parent: FDDNode, ofType childType: NodeType) -> FDDNode {
        let newNode: FDDNode
        switch childType {
        case .program: newNode = Program(name: "New Program")
        case .project: newNode = Project(name: "New Project")
        case .aspect:  newNode = Aspect(name: "New Aspect")
//            if let aspect = newNode as? Aspect {
//                aspect.info = AspectInfo()
//                aspect.info?.addDefaultMilestones()
//            }
        case .subject: newNode = Subject(name: "New Subject")
        case .activity: newNode = Activity(name: "New Activity")
        case .feature:
            let feature = Feature(name: "New Feature")
            if let aspect = feature.findParentAspect(),
               let definitions = aspect.info?.milestoneDefinitions {
                feature.milestones = definitions.map { definition in
                    Milestone(planned: Date(), definition: definition)
                }
            }

            if let project = feature.findParentProject(),
               let firstWorkPackage = project.workPackages?.first {
                feature.workPackageId = firstWorkPackage.id
            }
            newNode = feature
        }
        
        undoManager?.registerUndo(withTarget: self) { target in
            parent.removeChild(newNode)
            target.appState.selectedNode = parent
        }
        
        parent.addChild(newNode)
        return newNode
    }
}
