import SwiftUI

struct ProjectView: View {
    @ObservedObject var project: Project

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 20) {
                GroupBox {
                    VStack(alignment: .leading, spacing: 12) {
                        TextField("Project Name", text: $project.name)
                            .textFieldStyle(.roundedBorder)
                    }
                    .padding(.vertical, 8)
                } label: {
                    Text("General Information")
                        .font(.headline)
                        .foregroundStyle(.secondary)
                }

                WorkPackageView(project: project)

                Spacer()
            }
            .padding()
        }
        .background(Color(.windowBackgroundColor))
    }
}
