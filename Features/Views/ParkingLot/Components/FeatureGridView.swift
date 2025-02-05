import SwiftUI
import UniformTypeIdentifiers

struct FeatureGridView: View {
    @EnvironmentObject private var document: FeaturesDocument
    @EnvironmentObject var appState: AppState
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
                features = selectedNode.getChildren(ofType: .feature)
            }
        }
        .onChange(of: appState.selectedNode) {
            if let selectedNode = appState.selectedNode {
                features = selectedNode.getChildren(ofType: .feature)
            }
        }
    }

    private func renderActivityGroups(from node: FDDNode, availableWidth: CGFloat) -> some View {
        FlowLayout(spacing: 20) {
            let allFeatures = node.getChildren(ofType: .feature)
            let activityOrder = getActivityOrder(from: node)
            let groupedFeatures = Dictionary(grouping: allFeatures) { ($0.parent as? Activity)?.id }

            ForEach(activityOrder, id: \.id) { activity in
                if let featuresForActivity = groupedFeatures[activity.id] {
                    GridGroupView(
                        title: activity.name,
                        items: itemBinding(for: activity),
                        groupId: 0,
                        availableWidth: availableWidth,
                        draggedItem: $draggedFeature,
                        getUndoManager: { appState.getUndoManager() }
                    )
                }
            }
        }
    }

    private func itemBinding(for activity: Activity) -> Binding<[Feature]> {
        Binding<[Feature]>(
            get: {
                features.filter { $0.parentActivity?.id == activity.id }
            },
            set: { newFeatures in
                if let selectedNode = appState.selectedNode {
                    let allFeatures = selectedNode.getChildren(ofType: .feature).compactMap { $0 as? Feature }
                    var mutableFeatures = allFeatures
                    for feature in newFeatures {
                        if let index = mutableFeatures.firstIndex(where: { $0.id == feature.id }) {
                            mutableFeatures[index] = feature
                        }
                    }
                    self.features = mutableFeatures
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
