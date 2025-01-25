import SwiftUI

struct OverallFeaturesList: View {
    @EnvironmentObject var appState: AppState
    @EnvironmentObject var document: FeaturesDocument
    
    var body: some View {
        VStack(spacing: 0) {
            headerView
            columnHeaders
                .padding()
            featureList
        }
        .padding(.horizontal)
    }
    
    private var headerView: some View {
        HStack {
            Text("Overall Features").font(.headline)
            Spacer()
            Button {
                 let newFeature = document.createFeature()
                 newFeature.displayOrder = appState.unassignedFeatures.count
            } label: {
                HStack {
                    Image(systemName: "plus.circle.fill")
                    Text("New Feature")
                }
            }
        }
    }
    
    private var columnHeaders: some View {
        HStack {
            Text("Name").frame(maxWidth: .infinity, alignment: .leading)
            Text("Initials").frame(width: 80)
            Spacer().frame(width: 30)
        }
    }
    
    private var featureList: some View {
        let activities = appState.rootNode?.queryNodes(ofType: .activity) as? [Activity] ?? []
        
        return List {
            ForEach(appState.unassignedFeatures.sorted(by: { ($0.displayOrder ?? 0) < ($1.displayOrder ?? 0) })) { feature in
                FeatureRow(feature: Binding(
                    get: { feature },
                    set: { updatedFeature in
                        if let index = appState.unassignedFeatures.firstIndex(where: { $0.id == updatedFeature.id }) {
                            appState.unassignedFeatures[index] = updatedFeature
                        }
                    }))
                .contextMenu {
                    ForEach(activities, id: \.id) { activity in
                        Button {
                            document.deleteFeature(feature: feature)
                            feature.parent?.removeChild(feature)
                            feature.displayOrder = (activity.features?.count ?? 0)
                            activity.addChild(feature)
                            activity.renumberFeatures()
                        } label: {
                            Text(activity.pathDescription)
                        }
                    }
                }
                .swipeActions {
                    Button(role: .destructive) {
                        document.deleteFeature(feature: feature)
                    } label: {
                        Label("Delete", systemImage: "trash")
                    }
                }
            }
            .onMove { indices, offset in
                moveFeatures(from: indices, to: offset)
            }
        }
    }
    
    private func moveFeatures(from indices: IndexSet, to offset: Int) {
         var updatedFeatures = appState.unassignedFeatures
         updatedFeatures.move(fromOffsets: indices, toOffset: offset)
         for (index, feature) in updatedFeatures.enumerated() {
            feature.displayOrder = index
        }
         appState.unassignedFeatures = updatedFeatures
    }
}
