import SwiftUI

struct ProjectView: View {
    @ObservedObject var project: Project
    
    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 20) {
                // General Information Section
                GroupBox("General Information") {
                    VStack(alignment: .leading, spacing: 12) {
                        TextField("Project Name", text: $project.name)
                            .textFieldStyle(.roundedBorder)
                    }
                    .padding(.vertical, 8)
                }
                
                // Work Packages Section
                WorkPackageView(project: project)
                
                // Features Section
                FeatureListView(project: project)
                
                Spacer()
            }
            .padding()
        }
        .background(Color(.windowBackgroundColor))
    }
}
