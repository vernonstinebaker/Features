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
        ScrollView(.horizontal) {
            VStack(spacing: 20) {
                if let selectedNode = document.selectedNode {
                    if let activity = selectedNode as? Activity {
                        if let features = activity.features {
                            FeatureSection(
                                features: features,
                                subject: activity.parent as? Subject,
                                draggedFeature: $draggedFeature,
                                isDragging: $isDragging
                            )
                        }
                    } else {
                        let features = selectedNode.queryFeatures()
                        let groupedFeatures = Dictionary(grouping: features) { feature in
                            (feature.parent?.parent as? Subject)?.name ?? "Ungrouped"
                        }
                        
                        ForEach(Array(groupedFeatures.keys.sorted()), id: \.self) { key in
                            if let features = groupedFeatures[key] {
                                FeatureSection(
                                    features: features,
                                    subject: features.first?.parent?.parent as? Subject,
                                    draggedFeature: $draggedFeature,
                                    isDragging: $isDragging
                                )
                            }
                        }
                    }
                }
            }
            .padding()
        }
    }
}

struct FeatureSection: View {
    let features: [Feature]
    let subject: Subject?
    @Binding var draggedFeature: Feature?
    @Binding var isDragging: Bool
    
    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            if let subject = subject {
                HStack {
                    Text(subject.name)
                        .font(.title2)
                    if let prefix = subject.prefix {
                        Text("(\(prefix))")
                            .font(.title2)
                    }
                }
                .padding(.leading, 10)
            }
            
            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 15) {
                    ForEach(features) { feature in
                        FeatureBoxView(feature: feature)
                            .onDrag {
                                self.draggedFeature = feature
                                self.isDragging = true
                                return NSItemProvider(object: feature.id.uuidString as NSString)
                            }
                            .onDrop(of: [.text], delegate: FeatureDropDelegate(
                                feature: feature,
                                draggedFeature: $draggedFeature,
                                isDragging: $isDragging
                            ))
                            .overlay(
                                RoundedRectangle(cornerRadius: 5)
                                    .stroke(isDragging ? Color.blue : Color.clear, lineWidth: 2)
                            )
                    }
                }
                .padding(.horizontal)
            }
        }
        .padding(.vertical)
        .background(RoundedRectangle(cornerRadius: 8)
            .stroke(Color.gray.opacity(0.3), lineWidth: 1))
    }
}

struct FeatureDropDelegate: DropDelegate {
    let feature: Feature
    @Binding var draggedFeature: Feature?
    @Binding var isDragging: Bool
    
    func performDrop(info: DropInfo) -> Bool {
        guard let draggedFeature = self.draggedFeature,
              let activity = feature.parentActivity,
              var features = activity.features else {
            self.isDragging = false
            return false
        }
        
        withAnimation {
            if let fromIndex = features.firstIndex(where: { $0.id == draggedFeature.id }),
               let toIndex = features.firstIndex(where: { $0.id == feature.id }) {
                features.move(fromOffsets: IndexSet(integer: fromIndex),
                            toOffset: toIndex > fromIndex ? toIndex + 1 : toIndex)
                activity.features = features
                activity.objectWillChange.send()
            }
        }
        
        self.draggedFeature = nil
        self.isDragging = false
        return true
    }
    
    func dropEntered(info: DropInfo) {
        guard let draggedFeature = self.draggedFeature,
              draggedFeature.id != feature.id else { return }
        
        withAnimation {
            if let activity = feature.parentActivity,
               var features = activity.features,
               let fromIndex = features.firstIndex(where: { $0.id == draggedFeature.id }),
               let toIndex = features.firstIndex(where: { $0.id == feature.id }) {
                features.move(fromOffsets: IndexSet(integer: fromIndex),
                            toOffset: toIndex > fromIndex ? toIndex + 1 : toIndex)
                activity.features = features
                activity.objectWillChange.send()
            }
        }
    }
    
    func dropUpdated(info: DropInfo) -> DropProposal? {
        return DropProposal(operation: .move)
    }
    
    func validateDrop(info: DropInfo) -> Bool {
        guard let draggedFeature = self.draggedFeature else { return false }
        return draggedFeature.parentActivity?.id == feature.parentActivity?.id
    }
}
