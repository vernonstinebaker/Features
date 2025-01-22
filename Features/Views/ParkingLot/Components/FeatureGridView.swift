import SwiftUI
import UniformTypeIdentifiers

struct FeatureGridView: View {
    @EnvironmentObject private var document: FeaturesDocument
    @ObservedObject var activity: Activity
    @State private var draggedFeature: Feature?
    @State private var isDragging = false

    init(activity: Activity?) {
        _activity = ObservedObject(initialValue: activity ?? Activity(name: "Default Activity"))
    }

    var body: some View {
        GeometryReader { geometry in
            ScrollView {
                FlowLayout(spacing: 20) {
                    if let selectedNode = document.selectedNode {
                        let allFeatures = selectedNode.queryFeatures()

                        // Get activity ordering from tree structure
                        let activityOrder = getActivityOrder(from: selectedNode)
                        
                        let groupedFeatures = Dictionary(grouping: allFeatures) { feature in
                            (feature.parent as? Activity)?.name ?? "Ungrouped"
                        }

                        ForEach(activityOrder, id: \.self) { activityName in
                           if let features = groupedFeatures[activityName],
                              let activity = features.first?.parent as? Activity {
                                GridGroupView(
                                    title: activityName,
                                    items: Binding(
                                        get: { allFeatures.filter { ($0.parent as? Activity)?.id == activity.id } },
                                        set: { newFeatures in
                                            if let firstFeature = newFeatures.first,
                                               let activity = firstFeature.parent as? Activity {
                                                activity.features = newFeatures
                                            }
                                        }
                                    ),
                                    groupId: 0,
                                    availableWidth: geometry.size.width - 40
                                )
                            }
                        }
                    }
                }
                .padding()
            }
        }
    }
    
    private func getActivityOrder(from node: FDDNode) -> [String] {
        var activityNames: [String] = []
        
        func traverse(_ currentNode: FDDNode) {
            if let activity = currentNode as? Activity {
                activityNames.append(activity.name)
            }
            
            for child in currentNode.children {
                traverse(child)
            }
        }
        
        if node is Activity {
            activityNames = [node.name]
        } else {
           for child in node.children {
               traverse(child)
           }
        }
        
       
       return activityNames
    }
}
