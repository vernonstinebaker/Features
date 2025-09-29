import SwiftUI
import UniformTypeIdentifiers

struct FeatureGridView: View {
    @EnvironmentObject private var document: FeaturesDocument
    @EnvironmentObject var uiState: UIState
    @Binding var draggedFeature: Feature?
    @Binding var isDragging: Bool
    @State private var features: [Feature] = []
    @State private var fitLayout: ParkingLotFitLayout? = nil
    @State private var optimalLayoutResult: OptimalLayoutResult? = nil
    @State private var showFitMetrics: Bool = false

    init(draggedFeature: Binding<Feature?>, isDragging: Binding<Bool>) {
        _draggedFeature = draggedFeature
        _isDragging = isDragging
    }

    var body: some View {
        GeometryReader { geometry in
            ZStack(alignment: .topTrailing) {
                if uiState.isParkingLotFitActive {
                    if uiState.parkingLotPackingMode == .optimal {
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
                    } else if let layout = fitLayout {
                        FitParkingLotView(layout: layout)
                    } else {
                        defaultParkingLot(availableWidth: geometry.size.width - 40)
                    }
                } else {
                    defaultParkingLot(availableWidth: geometry.size.width - 40)
                }

                fitControls(containerSize: geometry.size)
                    .padding(.top, 12)
                    .padding(.trailing, 12)
                if showFitMetrics, uiState.isParkingLotFitActive {
                    if uiState.parkingLotPackingMode == .optimal, let optimalResult = optimalLayoutResult {
                        OptimalLayoutStatsView(layoutResult: optimalResult)
                            .padding(.top, 60)
                            .padding(.trailing, 12)
                            .transition(.opacity)
                    } else if let layout = fitLayout {
                        FitMetricsOverlay(layout: layout, mode: uiState.parkingLotPackingMode)
                            .padding(.top, 60)
                            .padding(.trailing, 12)
                            .transition(.opacity)
                    }
                }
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
            fitLayout = nil
        }
        .onChange(of: uiState.selectedNode) { _ in
            if let selectedNode = uiState.selectedNode {
                features = selectedNode.getChildren(ofType: .feature)
            }
            uiState.isParkingLotFitActive = false
            fitLayout = nil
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
            Picker("Packing", selection: $uiState.parkingLotPackingMode) {
                ForEach(UIState.ParkingLotPackingMode.allCases) { mode in
                    Text(mode.label).tag(mode)
                }
            }
            .onChange(of: uiState.parkingLotPackingMode) { _, _ in
                if uiState.isParkingLotFitActive {
                    if let selectedNode = uiState.selectedNode {
                        if uiState.parkingLotPackingMode == .optimal {
                            calculateOptimalLayout(containerSize: containerSize, from: selectedNode)
                        } else {
                            fitLayout = ParkingLotFitPlanner.computeLayout(
                                containerSize: containerSize,
                                groups: buildActivityGroups(from: selectedNode),
                                mode: uiState.parkingLotPackingMode
                            )
                        }
                    }
                }
            }
            .help("Select packing strategy")
            Button(action: { activateFitLayout(for: containerSize) }) {
                Image(systemName: "rectangle.expand.vertical")
            }
            .help("Fit parking lot to canvas")

            Button(action: resetToDefault) {
                Image(systemName: "arrow.uturn.backward")
            }
            .disabled(!uiState.isParkingLotFitActive)
            .help("Return to default layout")
            Button(action: { showFitMetrics.toggle() }) {
                Image(systemName: showFitMetrics ? "eye.slash" : "eye")
            }
            .disabled(!uiState.isParkingLotFitActive)
            .help(showFitMetrics ? "Hide metrics" : "Show metrics")
        }
        .padding(8)
        .background(.ultraThinMaterial)
        .cornerRadius(8)
    }

    private func activateFitLayout(for size: CGSize) {
        guard let selectedNode = uiState.selectedNode else { return }
        
        if uiState.parkingLotPackingMode == .optimal {
            calculateOptimalLayout(containerSize: size, from: selectedNode)
        } else {
            fitLayout = ParkingLotFitPlanner.computeLayout(
                containerSize: size,
                groups: buildActivityGroups(from: selectedNode),
                mode: uiState.parkingLotPackingMode
            )
            optimalLayoutResult = nil
        }
        
        uiState.isParkingLotFitActive = (fitLayout != nil || optimalLayoutResult != nil)
    }

    private func recalculateFitLayout(for size: CGSize) {
        guard uiState.isParkingLotFitActive, let selectedNode = uiState.selectedNode else { return }
        
        if uiState.parkingLotPackingMode == .optimal {
            calculateOptimalLayout(containerSize: size, from: selectedNode)
        } else {
            fitLayout = ParkingLotFitPlanner.computeLayout(
                containerSize: size,
                groups: buildActivityGroups(from: selectedNode),
                mode: uiState.parkingLotPackingMode
            )
        }
    }

    private func resetToDefault() {
        uiState.isParkingLotFitActive = false
        fitLayout = nil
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
        fitLayout = nil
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

// MARK: - Fit Layout Rendering

private struct FitParkingLotView: View {
    let layout: ParkingLotFitLayout

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: layout.rowSpacing) {
                ForEach(layout.rows) { row in
                    HStack(alignment: .top, spacing: layout.groupSpacing) {
                        ForEach(row.groups) { group in
                            FitGroupView(group: group, layout: layout)
                        }
                    }
                }
            }
            .padding(.horizontal, layout.horizontalMargin / 2)
            .padding(.vertical, layout.verticalMargin / 2)
        }
    }
}

private struct FitGroupView: View {
    let group: ParkingLotFitLayout.Group
    let layout: ParkingLotFitLayout

    var body: some View {
        VStack(alignment: .leading, spacing: layout.sectionSpacing) {
            Text(group.title)
                .font(.system(size: 17 * layout.scale, weight: .semibold))
                .frame(maxWidth: .infinity, alignment: .center)

            ForEach(Array(group.featureRows.enumerated()), id: \.offset) { _, features in
                HStack(alignment: .top, spacing: layout.spacing) {
                    ForEach(features, id: \.id) { feature in
                        FitFeatureCard(feature: feature, layout: layout)
                    }
                }
            }
        }
        .padding(layout.padding)
        .background(
            RoundedRectangle(cornerRadius: 10 * layout.scale)
                .stroke(Color.gray.opacity(0.3), lineWidth: 1 * layout.scale)
        )
        .frame(width: group.size.width, height: group.size.height, alignment: .topLeading)
    }
}

private struct FitMetricsOverlay: View {
    let layout: ParkingLotFitLayout
    let mode: UIState.ParkingLotPackingMode

    private struct RowStat: Identifiable { let id = UUID(); let index: Int; let utilization: CGFloat }

    private func rowUtilization(row: ParkingLotFitLayout.Row) -> CGFloat {
        let groupsWidth = row.groups.reduce(CGFloat(0)) { $0 == 0 ? $1.size.width : $0 + layout.groupSpacing + $1.size.width }
        let avail = layout.availableContentWidth
        if avail <= 0 { return 0 }
        return min(1.0, groupsWidth / avail)
    }

    private var rowStats: [RowStat] {
        layout.rows.enumerated().map { (idx, row) in
            RowStat(index: idx, utilization: rowUtilization(row: row))
        }
    }

    private var avgUtil: CGFloat {
        let utils = layout.rows.map { rowUtilization(row: $0) }
        if utils.isEmpty { return 0 }
        return utils.reduce(0,+)/CGFloat(utils.count)
    }

    private var minUtil: CGFloat { layout.rows.map { rowUtilization(row: $0) }.min() ?? 0 }
    private var maxUtil: CGFloat { layout.rows.map { rowUtilization(row: $0) }.max() ?? 0 }

    var body: some View {
        VStack(alignment: .leading, spacing: 6) {
            Text("Fit Metrics - \(mode.label)").font(.headline)
            Text(String(format: "Scale: %.3f", layout.scale))
            Text(String(format: "Rows: %d", layout.rows.count))
            Text(String(format: "Avg Row Util: %.1f%%", avgUtil*100))
            Text(String(format: "Min Row Util: %.1f%%", minUtil*100))
            Text(String(format: "Max Row Util: %.1f%%", maxUtil*100))
            Divider()
            ForEach(rowStats) { stat in
                HStack {
                    Text("Row \(stat.index+1)")
                    Spacer()
                    Text(String(format: "%.1f%%", stat.utilization*100))
                }
                .font(.caption)
            }
        }
        .padding(10)
        .background(.ultraThinMaterial)
        .cornerRadius(8)
        .shadow(radius: 4)
        .frame(maxWidth: 200)
    }
}

private struct FitFeatureCard: View {
    @ObservedObject var feature: Feature
    let layout: ParkingLotFitLayout

    private var scale: CGFloat { layout.scale }

    var body: some View {
        FeatureBoxView(
            featureName: Binding(
                get: { feature.name },
                set: { newValue in
                    feature.name = newValue
                }
            ),
            feature: feature,
            scale: scale
        )
    }
}
