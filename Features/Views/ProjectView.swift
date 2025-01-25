import SwiftUI

struct ProjectView: View {
    @ObservedObject var project: Project
    @FocusState private var nameFieldIsFocused: Bool

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 20) {
                GroupBox {
                    VStack(alignment: .leading, spacing: 12) {
                        TextField("Project Name", text: $project.name)
                            .textFieldStyle(.roundedBorder)
                            .focused($nameFieldIsFocused)
                    }
                    .padding(.vertical, 8)
                } label: {
                    Text("General Information")
                        .font(.headline)
                        .foregroundStyle(.secondary)
                }

                WorkPackageList(project: project)

                Spacer()
            }
            .padding()
        }
        .background(Color(.windowBackgroundColor))
        .onAppear {
             DispatchQueue.main.async {
                 nameFieldIsFocused = true
             }
         }
    }
}
