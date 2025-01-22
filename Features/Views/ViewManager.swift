import SwiftUI
import Combine

struct ViewManager: View {
    @ObservedObject var node: FDDNode
    @Binding var selectedNode: FDDNode?
    @EnvironmentObject var document: FeaturesDocument
    @State private var selectedTab: Int = 0

    var body: some View {
        VStack(spacing: 0) {
            // Title bar at the top
            if selectedTab == 0 {
                DetailTitleBar(node: node)
            } else if selectedTab == 1 {
                DetailTitleBar(node: FDDNode(name: "Overall Feature List", type: .feature))
            }
            
            // Main content
            TabView(selection: $selectedTab) {
                viewForNode(node)
                    .tabItem {
                        Label("Details", systemImage: "list.bullet.rectangle")
                    }
                    .tag(0)
                    .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
                
                if selectedNode != nil {
                  ParkingLotView()
                        .tabItem {
                            Label("Parking Lot Chart", systemImage: "car.top.lane.dashed.badge.steeringwheel")
                        }
                        .tag(2)
                        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
                 }


                if let project = findProject(from: document.rootNode) {
                    OverallFeaturesList(project: project, selectedNode: $selectedNode)
                        .tabItem {
                            Label("Overall Feature List", systemImage: "list.bullet")
                        }
                        .tag(1)
                        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
                }
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity) // Ensure TabView fills the available space

            // Breadcrumb at the bottom
            BreadcrumbView(selectedNode: $selectedNode)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity) // Ensure the entire ViewManager fills the available space
    }
    
    private func findProject(from node: FDDNode?) -> Project? {
        if let project = node as? Project {
            return project
        }

        for child in node?.children ?? [] {
            if let project = findProject(from: child) {
                return project
            }
        }
        return nil
    }

    @ViewBuilder
    private func viewForNode(_ node: FDDNode) -> some View {
        switch node {
        case let program as Program:
            ProgramView(program: program)
        case let project as Project:
            ProjectView(project: project)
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
