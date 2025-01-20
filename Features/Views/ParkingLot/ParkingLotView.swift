import SwiftUI

struct ParkingLotView: View {
    @EnvironmentObject var document: FeaturesDocument
    @State private var showError = false
    @State private var errorMessage = ""
    
    var body: some View {
        VStack {
            Text("Parking Lot Chart")
                .font(.largeTitle)
                .padding()
            
            if let selectedNode = document.selectedNode {
                switch selectedNode.type {
                case .program, .project, .aspect, .subject, .feature:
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
