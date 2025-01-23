import SwiftUI

struct OverallFeaturesList: View {
    @ObservedObject var project: Project
    @EnvironmentObject var appState: AppState
    
    var body: some View {
        VStack(spacing: 0) {
            headerView
            columnHeaders
            featureList
        }
        .padding(.horizontal)
    }
    
    private var headerView: some View {
        HStack {
            Text("Overall Features").font(.headline)
            Spacer()
            Button {
                let newFeature = Feature(name: "New Feature")
                newFeature.displayOrder = project.features?.count ?? 0
                project.addFeature(newFeature)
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
        List {
            ForEach(project.features ?? []) { feature in
                FeatureRow(feature: Binding(get: { feature }, set: { _ in }))
                    .contextMenu {
                        ForEach(project.queryActivities(), id: \.id) { activity in
                            Button {
                                feature.parent?.removeChild(feature)
                                feature.displayOrder = activity.children.count
                                activity.addChild(feature)
                                if let index = project.features?.firstIndex(of: feature) {
                                    project.features?.remove(at: index)
                                    project.renumberDisplayOrders()
                                }
                            } label: {
                                Text(activity.pathDescription)
                            }
                        }
                    }
            }
            .onMove { indices, offset in
                project.features?.move(fromOffsets: indices, toOffset: offset)
                project.renumberDisplayOrders()
            }
        }
    }
}
