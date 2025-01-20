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
                if selectedNode.queryFeatures().isEmpty {
                    Text("No features to display.")
                        .font(.title3)
                        .padding()
                        .foregroundColor(.gray)
                } else {
                    FeatureGridView()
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
