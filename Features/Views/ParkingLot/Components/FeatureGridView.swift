import SwiftUI
import UniformTypeIdentifiers

struct FeatureGridView: View {
    @EnvironmentObject private var document: FeaturesDocument
    @EnvironmentObject private var appState: AppState
    @Binding var draggedFeature: Feature?
    @Binding var isDragging: Bool
    @State private var features: [Feature] = []
    
    init(draggedFeature: Binding<Feature?>, isDragging: Binding<Bool>) {
        _draggedFeature = draggedFeature
        _isDragging = isDragging
    }
    
    var body: some View {
        GeometryReader { geometry in
            ScrollView {
                if let selectedNode = appState.selectedNode {
                    renderActivityGroups(from: selectedNode, availableWidth: geometry.size.width - 40)
                }
            }
        }
        .onAppear {
             if let selectedNode = appState.selectedNode {
                 features = selectedNode.queryFeatures()
             }
         }
        .onChange(of: appState.selectedNode) {
            if let selectedNode = appState.selectedNode {
                 features = selectedNode.queryFeatures()
             }
        }
    }
    
    private func renderActivityGroups(from node: FDDNode, availableWidth: CGFloat) -> some View {
        FlowLayout(spacing: 20) {
            let allFeatures = node.queryFeatures()
            let activityOrder = getActivityOrder(from: node)
            let groupedFeatures = Dictionary(grouping: allFeatures) { ($0.parent as? Activity)?.id }
            
            ForEach(activityOrder, id: \.id) { activity in
                if groupedFeatures[activity.id] != nil {
                    GridGroupView(
                        title: activity.name,
                        items: Binding(
                            get: { features.filter { $0.parentActivity?.id == activity.id } },
                            set: { newFeatures in
                                if let selectedNode = appState.selectedNode {
                                    var allFeatures = selectedNode.queryFeatures()
                                    for feature in newFeatures {
                                        if let index = allFeatures.firstIndex(where: { $0.id == feature.id }) {
                                          allFeatures[index] = feature
                                        }
                                    }
                                    self.features = allFeatures
                                }
                            }
                         ),
                        groupId: 0,
                        availableWidth: availableWidth,
                        draggedItem: $draggedFeature,
                        getUndoManager: { appState.getUndoManager() }
                    )
                }
            }
        }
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
