import SwiftUI

struct ProjectView: View {
    @ObservedObject var project: Project
    @Binding var selectedNode: FDDNode?

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 20) {
                GroupBox("General Information") {
                    VStack(alignment: .leading, spacing: 12) {
                        TextField("Project Name", text: $project.name)
                            .textFieldStyle(.roundedBorder)
                    }
                    .padding(.vertical, 8)
                }

                WorkPackageView(project: project)
                FeatureListView(project: project, selectedNode: $selectedNode)

                Spacer()
            }
            .padding()
        }
        .background(Color(.windowBackgroundColor))
    }
}
