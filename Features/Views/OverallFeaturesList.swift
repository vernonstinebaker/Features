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
                document.createUnassignedFeature()
            } label: {
                HStack {
                    Image(systemName: "plus.circle.fill")
                        .foregroundColor(.accentColor)
                    Text("New Feature")
                        .foregroundColor(.accentColor)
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
        let activities = appState.rootNode?.getChildren(ofType: .activity) as? [Activity] ?? []

        return List {
            ForEach(sortedUnassignedFeatures) { feature in
                FeatureRowWrapper(feature: feature)
                    .contextMenu {
                        ForEach(activities, id: \.id) { activity in
                            Button {
                                document.moveFeatureToActivity(feature: feature, activity: activity)
                            } label: {
                                Text(activity.pathDescription)
                            }
                        }
                    }
                    .swipeActions {
                        Button(role: .destructive) {
                            document.deleteUnassignedFeature(feature: feature)
                        } label: {
                            Label("Delete", systemImage: "trash")
                        }
                    }
            }
            .onMove { indices, offset in
                appState.document?.unassignedFeatureManager.moveFeature(fromOffsets: indices, toOffset: offset)
            }
        }
    }

    private var sortedUnassignedFeatures: [Feature] {
        return appState.unassignedFeatures.sorted {
            ( $0.displayOrder ?? 0) < ($1.displayOrder ?? 0)
        }
    }
}

struct FeatureRowWrapper: View {
    @ObservedObject var feature: Feature

    var body: some View {
        FeatureRow(feature: Binding(
            get: { feature },
            set: { updatedFeature in
                feature.name = updatedFeature.name
                feature.initials = updatedFeature.initials
            }
        ))
    }
}
