import SwiftUI
import Combine

struct NodeViewRouter: View {
    @ObservedObject var node: FDDNode
    @Binding var selectedNode: FDDNode?

    var body: some View {
        VStack(spacing: 0) {
            // Title bar at the top
            DetailTitleBar(node: node)

            // Main content
            TabView {
                viewForNode(node)
                    .tabItem {
                        Label("Details", systemImage: "list.bullet.rectangle")
                    }
                ParkingLotView()
                    .tabItem {
                        Label("Parking Lot", systemImage: "car.top.lane.dashed.badge.steeringwheel")
                    }
            }

            // Breadcrumb at the bottom
            BreadcrumbView(selectedNode: $selectedNode)
        }
    }

    private func pathToNode(_ node: FDDNode) -> [FDDNode] {
        var path: [FDDNode] = []
        var currentNode: FDDNode? = node
        while let current = currentNode {
            path.insert(current, at: 0)
            currentNode = current.parent
        }
//        print("Path recalculated: \(path.map { $0.name })")
        return path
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
