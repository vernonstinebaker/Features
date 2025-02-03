import Foundation
import UniformTypeIdentifiers

extension FeaturesDocument {
    func addChild(to parent: FDDNode, ofType childType: NodeType) -> FDDNode {
        let newNode: FDDNode
        switch childType {
        case .program: newNode = Program(name: "New Program")
        case .project: newNode = Project(name: "New Project")
        case .aspect:
            let aspect = Aspect(name: "New Aspect")
            let aspectInfo = AspectInfo()
            aspectInfo.undoManager = undoManager
            aspect.info = aspectInfo
            newNode = aspect
        case .subject: newNode = Subject(name: "New Subject")
        case .activity: newNode = Activity(name: "New Activity")
        case .feature:
            let feature = Feature(name: "New Feature")
            feature.parent = parent
            if let aspect = feature.findParentAspect(),
               let definitions = aspect.info?.milestoneDefinitions {
                feature.milestones = []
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
        
//         if let feature = newNode as? Feature {
//             if feature.findParentAspect() != nil {
//               feature.updateMilestones()
//             }
//        }
        
        return newNode
    }
}

extension UTType {
    static var featuresDocument: UTType { UTType(exportedAs: "plus.agility.features") }
}
