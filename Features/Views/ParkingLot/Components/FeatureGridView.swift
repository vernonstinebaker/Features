import SwiftUI
import UniformTypeIdentifiers

struct FeatureGridView: View {
    @EnvironmentObject private var document: FeaturesDocument
    @EnvironmentObject var uiState: UIState
    @Binding var draggedFeature: Feature?
    @Binding var isDragging: Bool
    @State private var features: [Feature] = []

    @State private var optimalLayoutResult: OptimalLayoutResult? = nil


    init(draggedFeature: Binding<Feature?>, isDragging: Binding<Bool>) {
        _draggedFeature = draggedFeature
        _isDragging = isDragging
    }

    var body: some View {
        GeometryReader { geometry in
            ZStack(alignment: .topTrailing) {
                if uiState.isParkingLotFitActive {
                    if let optimalResult = optimalLayoutResult {
                        ScrollView([.horizontal, .vertical]) {
                            OptimalParkingLotCanvas(
                                layoutResult: optimalResult,
                                spacing: 12,
                                groupPadding: 12,
                                headerHeight: 32
                            )
                        }
                    } else {
                        Text("Calculating optimal layout...")
                            .frame(maxWidth: .infinity, maxHeight: .infinity)
                    }
                } else {
                    defaultParkingLot(availableWidth: geometry.size.width - 40)
                }

                fitControls(containerSize: geometry.size)
                    .padding(.top, 12)
                    .padding(.trailing, 12)
            }
            .onChange(of: geometry.size) { _, newSize in
                recalculateFitLayout(for: newSize)
            }
        }
        .onAppear {
            if let selectedNode = uiState.selectedNode {
                features = selectedNode.getChildren(ofType: .feature)
            }
            uiState.isParkingLotFitActive = false
        }
        .onChange(of: uiState.selectedNode) { _ in
            if let selectedNode = uiState.selectedNode {
                features = selectedNode.getChildren(ofType: .feature)
            }
            uiState.isParkingLotFitActive = false
            optimalLayoutResult = nil
        }
    }

    private func defaultParkingLot(availableWidth: CGFloat) -> some View {
        ScrollView {
            if let selectedNode = uiState.selectedNode {
                renderActivityGroups(from: selectedNode, availableWidth: availableWidth)
            }
        }
    }

    private func renderActivityGroups(from node: FDDNode, availableWidth: CGFloat) -> some View {
        FlowLayout(spacing: 20) {
            let allFeatures = node.getChildren(ofType: .feature)
            let activityOrder = getActivityOrder(from: node)
            let groupedFeatures = Dictionary(grouping: allFeatures) { ($0.parent as? Activity)?.id }

            ForEach(activityOrder, id: \.id) { activity in
                if groupedFeatures[activity.id] != nil {
                    GridGroupView(
                        title: activity.name,
                        items: itemBinding(for: activity),
                        groupId: 0,
                        availableWidth: availableWidth,
                        draggedItem: $draggedFeature,
                        getUndoManager: { document.undoManager }
                    )
                }
            }
        }
    }

    private func fitControls(containerSize: CGSize) -> some View {
        HStack(spacing: 8) {
            Button(action: { activateFitLayout(for: containerSize) }) {
                Image(systemName: "rectangle.expand.vertical")
            }
            .help("Fit parking lot to canvas")

            Button(action: resetToDefault) {
                Image(systemName: "arrow.uturn.backward")
            }
            .disabled(!uiState.isParkingLotFitActive)
            .help("Return to default layout")
        }
        .padding(8)
        .background(.ultraThinMaterial)
        .cornerRadius(8)
    }

    private func activateFitLayout(for size: CGSize) {
        guard let selectedNode = uiState.selectedNode else { return }
        
        calculateOptimalLayout(containerSize: size, from: selectedNode)
        
        uiState.isParkingLotFitActive = (optimalLayoutResult != nil)
    }

    private func recalculateFitLayout(for size: CGSize) {
        guard uiState.isParkingLotFitActive, let selectedNode = uiState.selectedNode else { return }
        
        calculateOptimalLayout(containerSize: size, from: selectedNode)
    }

    private func resetToDefault() {
        uiState.isParkingLotFitActive = false
        optimalLayoutResult = nil
    }
    
    private func calculateOptimalLayout(containerSize: CGSize, from node: FDDNode) {
        let calculator = OptimalParkingLotLayoutCalculator(
            canvasSize: containerSize,
            featureAspectRatio: ViewConstants.width / ViewConstants.height,
            spacing: 12,
            margin: 20,
            groupPadding: 12,
            headerHeight: 32
        )
        
        let groupInputs = buildActivityGroups(from: node)
        optimalLayoutResult = calculator.calculateOptimalLayout(for: groupInputs)
    }

    private func buildActivityGroups(from node: FDDNode) -> [ParkingLotFitGroupInput] {
        let allFeatures = node.getChildren(ofType: .feature)
        let activityOrder = getActivityOrder(from: node)
        let groupedFeatures = Dictionary(grouping: allFeatures) { ($0.parent as? Activity)?.id }

        return activityOrder.compactMap { activity in
            guard let rawFeatures = groupedFeatures[activity.id] else { return nil }
            let features = rawFeatures.compactMap { $0 as? Feature }
            return ParkingLotFitGroupInput(title: activity.name, features: features)
        }
    }

    private func itemBinding(for activity: Activity) -> Binding<[Feature]> {
        Binding<[Feature]>(
            get: {
                features.filter { $0.parentActivity?.id == activity.id }
            },
            set: { newFeatures in
                if let selectedNode = uiState.selectedNode {
                    let allFeatures = selectedNode.getChildren(ofType: .feature).compactMap { $0 as? Feature }
                    var mutableFeatures = allFeatures
                    for feature in newFeatures {
                        if let index = mutableFeatures.firstIndex(where: { $0.id == feature.id }) {
                            mutableFeatures[index] = feature
                        }
                    }
                    features = mutableFeatures
                }
            }
        )
    }

    private func getActivityOrder(from node: FDDNode) -> [Activity] {
        var activities: [Activity] = []
        func traverse(_ currentNode: FDDNode) {
            if let activity = currentNode as? Activity {
                activities.append(activity)
            }
            for child in currentNode.children {
                traverse(child)
            }
        }
        if let activityNode = node as? Activity {
            activities = [activityNode]
        } else {
            traverse(node)
        }
        return activities
    }
}
