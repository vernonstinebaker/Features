import SwiftUI

struct ParkingLotView: View {
    @EnvironmentObject var document: FeaturesDocument
    @EnvironmentObject var appState: AppState
    @State private var showError = false
    @State private var errorMessage = ""
    
    var body: some View {
        VStack {
            if let selectedNode = appState.selectedNode {
                // Use DetailTitleBar to show node's type and name
                DetailTitleBar(node: selectedNode)
                
                switch selectedNode.type {
                case .program, .project, .aspect, .subject:
                    if selectedNode.queryFeatures().isEmpty {
                        Text("No features to display.")
                            .font(.title3)
                            .padding()
                            .foregroundColor(.gray)
                    } else {
                        FeatureGridView(activity: Activity(name: "Default Activity"))
                    }
                case .activity:
                    if let activity = selectedNode as? Activity {
                        if activity.queryFeatures().isEmpty {
                            Text("No features to display.")
                                .font(.title3)
                                .padding()
                                .foregroundColor(.gray)
                        } else {
                            FeatureGridView(activity: activity)
                        }
                    }
                case .feature:
                    // Render FeatureBoxView directly
                    if let feature = selectedNode as? Feature {
                        ScrollView {
                            HStack {
                                FeatureBoxView(feature: feature)
                                Spacer()
                           }
                        }
                    }
               }
           } else {
                Text("No node selected.")
                    .font(.title3)
                    .padding()
                    .foregroundColor(.gray)
            }
        }
    }
}
