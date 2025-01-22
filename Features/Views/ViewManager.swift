import SwiftUI
import Combine

struct ViewManager: View {
    @EnvironmentObject var appState: AppState
    @EnvironmentObject var document: FeaturesDocument

    var body: some View {
        VStack(spacing: 0) {
            // Title bar at the top
            if appState.selectedTab == 0 {
                if let selectedNode = appState.selectedNode {
                     DetailTitleBar(node: selectedNode)
                 }
            } else if appState.selectedTab == 1 {
                 if let selectedNode = appState.selectedNode {
                     DetailTitleBar(node: selectedNode)
                 }
            }
            
            // Main content
            TabView(selection: $appState.selectedTab) {
                if let selectedNode = appState.selectedNode {
                    viewForNode(selectedNode)
                        .tabItem {
                            Label("Details", systemImage: "list.bullet.rectangle")
                        }
                        .tag(0)
                        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
                }
                
                if appState.selectedNode != nil {
                    ParkingLotView()
                        .tabItem {
                            Label("Parking Lot Chart", systemImage: "car.top.lane.dashed.badge.steeringwheel")
                        }
                        .tag(2)
                        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
                 }

                if let project = findProject(from: document.appState.rootNode) {
                    OverallFeaturesList(project: project)
                        .tabItem {
                            Label("Overall Feature List", systemImage: "list.bullet")
                        }
                        .tag(1)
                        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
                }
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity) // Ensure TabView fills the available space

            // Breadcrumb at the bottom
            BreadcrumbView()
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
