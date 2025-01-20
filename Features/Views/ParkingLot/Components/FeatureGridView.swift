import SwiftUI
import UniformTypeIdentifiers

struct FeatureGridView: View {
    @EnvironmentObject private var document: FeaturesDocument
    @State private var draggedFeature: Feature?
    
    var body: some View {
        ScrollView {
            LazyVGrid(columns: [GridItem(.adaptive(minimum: 160), spacing: 15)], spacing: 15) {
                
                if let selectedNode = document.selectedNode {
                    switch selectedNode.type {
                    case .program:
                        FeatureSection(features: selectedNode.queryFeatures(), groupBy: { $0.findParentProject()?.name ?? "Orphaned Features" }) { feature in
                            featureBoxView(for: feature)
                        }
                    case .project:
                        FeatureSection(features: selectedNode.queryFeatures(), groupBy: { $0.findParentAspect()?.name ?? "Orphaned Features" }) { feature in
                           featureBoxView(for: feature)
                       }
                    case .aspect:
                         FeatureSection(features: selectedNode.queryFeatures(), groupBy: { $0.findParentSubject()?.name ?? "Orphaned Features" }) { feature in
                            featureBoxView(for: feature)
                        }
                    case .subject, .activity, .feature:
                           ForEach(selectedNode.queryFeatures(), id: \.id) { feature in
                                featureBoxView(for: feature)
                           }
                    }
                }
            }
            .padding()
        }
    }

    // Helper function to create a FeatureBoxView with drag, drop, and context menu
    private func featureBoxView(for feature: Feature) -> some View {
        FeatureBoxView(feature: feature)
            .onDrag {
                self.draggedFeature = feature
                return NSItemProvider(object: feature.name as NSString)
            }
            .onDrop(of: [.text], delegate: DropViewDelegate(feature: feature, draggedFeature: $draggedFeature))
    }
}

struct FeatureSection<T: Hashable & Comparable, Content: View>: View {
    let features: [Feature]
    let groupBy: (Feature) -> T
    @ViewBuilder let content: (Feature) -> Content
    
    var body: some View {
        let groupedFeatures = Dictionary(grouping: features, by: groupBy)
        
        ForEach(Array(groupedFeatures.keys.sorted()), id: \.self) { key in
            Section(header: Text(key as? String ?? "Orphaned Features").font(.title2).padding(.leading, 10)) {
                ForEach(groupedFeatures[key]!, id: \.id) { feature in
                   content(feature)
                }
            }
        }
    }
}


extension Feature {
    func findParentSubject() -> Subject? {
        var currentNode: FDDNode? = self
        while let parent = currentNode?.parent {
            if let subject = parent as? Subject {
                return subject
            }
            currentNode = parent
        }
        return nil
    }
}
