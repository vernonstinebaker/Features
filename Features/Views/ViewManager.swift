import SwiftUI
import Combine

struct ViewManager: View {
    @EnvironmentObject var uiState: UIState
    @EnvironmentObject var document: FeaturesDocument

    var body: some View {
        VStack(spacing: 0) {
            if uiState.selectedTab == 0 {
                if let selectedNode = uiState.selectedNode {
                    DetailTitleBar(node: selectedNode)
                }
            } else if uiState.selectedTab == 1 {
                if let selectedNode = uiState.selectedNode {
                    DetailTitleBar(node: selectedNode)
                }
            }
            
            TabView(selection: $uiState.selectedTab) {
                if let selectedNode = uiState.selectedNode {
                    viewForNode(selectedNode)
                        .tabItem {
                            Label("Details", systemImage: "list.bullet.rectangle")
                        }
                        .tag(0)
                        .accessibilityIdentifier("DetailsTab")
                        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
                        .environmentObject(uiState)
                }
                
                ParkingLotView()
                    .tabItem {
                        Label("Parking Lot Chart", systemImage: "car.top.lane.dashed.badge.steeringwheel")
                    }
                    .tag(2)
                    .accessibilityIdentifier("ParkingLotTab")
                    .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)

                OverallFeaturesList()
                    .tabItem {
                        Label("Overall Feature List", systemImage: "list.bullet")
                    }
                    .tag(1)
                    .accessibilityIdentifier("FeatureListTab")
                    .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity)

            BreadcrumbView()
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .environmentObject(uiState)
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
