import SwiftUI

struct ActivityView: View {
    @ObservedObject var activity: Activity

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 20) {
                GroupBox("General Information") {
                    VStack(alignment: .leading, spacing: 12) {
                        // Name Field
                        TextField("Name", text: $activity.name)
                            .textFieldStyle(.roundedBorder)
                        
                        TextField("Initials", text: Binding(
                            get: { activity.initials ?? "" },
                            set: { activity.initials = $0.isEmpty ? nil : $0 }
                        ))
                        .textFieldStyle(.roundedBorder)
                    }
                    .padding(.vertical, 8)
                }

                Spacer()
            }
            .padding()
        }
        .background(Color(.windowBackgroundColor))
        .navigationTitle(activity.name)
    }
}
