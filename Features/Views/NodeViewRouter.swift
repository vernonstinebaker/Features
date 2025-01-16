import SwiftUI

struct NodeViewRouter: View {
    @ObservedObject var node: FDDNode
    @Binding var selectedNode: FDDNode?

    var body: some View {
        viewForNode(node)
            .navigationTitle(node.name)
    }

    @ViewBuilder
    private func viewForNode(_ node: FDDNode) -> some View {
        switch node {
        case let program as Program:
            ProgramView(program: program)
        case let project as Project:
            ProjectView(project: project, selectedNode: $selectedNode)
        case let aspect as Aspect:
            AspectView(aspect: aspect)
        case let subject as Subject:
            SubjectView(subject: subject)
        case let activity as Activity:
            ActivityView(activity: activity)
        case let feature as Feature:
            FeatureView(feature: feature)
        default:
            Text("Unsupported node type")
        }
    }
}
