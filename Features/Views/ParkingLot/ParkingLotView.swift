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
                case .program, .project, .aspect, .subject, .activity:
                    if selectedNode.queryFeatures().isEmpty {
                        Text("No features to display.")
                            .font(.title3)
                            .padding()
                            .foregroundColor(.gray)
                    } else {
                        FeatureGridView(activity: selectedNode as? Activity)
                    }
                case .feature:
                     if let feature = selectedNode as? Feature {
                         FeatureBoxView(feature: feature)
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
