import SwiftUI
import UniformTypeIdentifiers

struct FeatureGridView: View {
    @EnvironmentObject private var document: FeaturesDocument
    @EnvironmentObject private var appState: AppState
    @ObservedObject var activity: Activity
    @State private var draggedFeature: Feature?
    @State private var isDragging = false

    init(activity: Activity?) {
        _activity = ObservedObject(initialValue: activity ?? Activity(name: "Default Activity"))
    }

    var body: some View {
        GeometryReader { geometry in
            ScrollView {
                if let selectedNode = appState.selectedNode, selectedNode.type == .subject, let subject = selectedNode as? Subject {
                    // Subject level view: Render a single group box
                    VStack(alignment: .leading, spacing: 8) {
                        HStack {
                            Spacer() // Pushes title to center
                            Text(subject.name)
                                .font(.title2)
                            if let prefix = subject.prefix {
                                Text(" (\(prefix))")
                                    .font(.title2)
                            }
                             Spacer() // Pushes title to center
                        }
                        .padding(.horizontal)

                       renderActivities(from: subject, availableWidth: geometry.size.width - 40)
                    }
                    .padding(12)
                    .background(
                        RoundedRectangle(cornerRadius: 10)
                            .strokeBorder(Color.gray.opacity(0.3), lineWidth: 1)
                    )
                    .padding()
                } else {
                    // Activity or lower level view
                    if let selectedNode = appState.selectedNode {
                        renderActivityGroups(from: selectedNode, availableWidth: geometry.size.width - 40)
                     }
                }
            }
        }
    }
    
    private func renderActivities(from subject: Subject, availableWidth: CGFloat) -> some View {
        
        return FlowLayout(spacing: 20) {
           ForEach(subject.children, id: \.self) { child in
               if let activity = child as? Activity {
                   GridGroupView(
                       title: activity.name,
                       items: Binding(
                           get: { activity.features ?? [] },
                           set: { newFeatures in
                               activity.features = newFeatures
                           }
                       ),
                       groupId: 0,
                       availableWidth: availableWidth
                   )
               }
           }
        }
    }


    private func renderActivityGroups(from node: FDDNode, availableWidth: CGFloat) -> some View {
         
           return  FlowLayout(spacing: 20) {
                let allFeatures = node.queryFeatures()

                 // Get activity ordering from tree structure
                let activityOrder = getActivityOrder(from: node)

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
                             availableWidth: availableWidth
                         )
                    }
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
