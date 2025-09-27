import SwiftUI
import UniformTypeIdentifiers

struct ParkingLotView: View {
    @EnvironmentObject var document: FeaturesDocument
    @EnvironmentObject var uiState: UIState
    @State private var showError = false
    @State private var errorMessage = ""
    @State private var draggedFeature: Feature?
    @State private var isDragging = false

    var body: some View {
        VStack {
            if let selectedNode = uiState.selectedNode {
                DetailTitleBar(node: selectedNode)
                
                if selectedNode.type == .feature {
                    if let feature = selectedNode as? Feature {
                        ScrollView {
                            HStack {
                                FeatureBoxView(
                                    featureName: Binding(
                                        get: { feature.name },
                                        set: { newValue in
                                            feature.name = newValue
                                        }
                                    ),
                                    feature: feature
                                )
                                .environmentObject(uiState)
                                Spacer()
                            }
                        }
                    }
                } else {
                    FeatureGridView(
                        draggedFeature: $draggedFeature,
                        isDragging: $isDragging
                    )
                }
            } else {
                Text("No node selected.")
                    .font(.title3)
                    .padding()
                    .foregroundColor(.gray)
            }
        }
        .environmentObject(uiState)
    }
}
