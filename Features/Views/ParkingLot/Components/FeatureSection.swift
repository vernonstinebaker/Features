import SwiftUI
import UniformTypeIdentifiers

struct FeatureSection: View {
    let features: [Feature]
    let subject: Subject?
    @Binding var draggedFeature: Feature?
    @Binding var isDragging: Bool
    @EnvironmentObject var appState: AppState
    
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
                        featureBoxView(for: feature)
                    }
                }
                .padding(.horizontal)
            }
        }
        .padding(.vertical)
        .background(RoundedRectangle(cornerRadius: 8)
            .stroke(Color.gray.opacity(0.3), lineWidth: 1))
    }
    
    private func featureBoxView(for feature: Feature) -> some View {
          FeatureBoxView(
               featureName: Binding(
                    get: { feature.name },
                    set: { newValue in
                         feature.name = newValue
                    }
               ),
              feature: feature)
              .environmentObject(appState)
              .onDrag {
                  self.draggedFeature = feature
                  self.isDragging = true
                  return NSItemProvider(object: feature.id.uuidString as NSString)
              }
              .onDrop(of: [.text], delegate: FeatureDropDelegate(
                feature: feature,
                draggedFeature: $draggedFeature,
                items: Binding(
                    get: { features },
                    set: { _ in } // do nothing, the features are set by the FeatureGridView when re-ordering is applied.
                ),
                getUndoManager: { UndoManagerSingleton.shared.undoManager }
              ))
              .overlay(
                  RoundedRectangle(cornerRadius: 5)
                      .stroke(isDragging ? Color.blue : Color.clear, lineWidth: 2)
              )
      }
}

