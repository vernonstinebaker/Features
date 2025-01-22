import SwiftUI

struct ActivityView: View {
    @ObservedObject var activity: Activity

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 20) {
                GroupBox {
                    VStack(alignment: .leading, spacing: 12) {
                        // Name Field
                        FormField(title: "Name", text: $activity.name)
                        
                        FormField(
                            title: "Initials",
                            text: Binding(
                                get: { activity.initials ?? "" },
                                set: { activity.initials = $0.isEmpty ? nil : $0 }
                            ),
                            isOptional: true
                        )
                    }
                    .padding(.vertical, 8)
                } label: {
                    Text("General Information")
                        .font(.headline)
                        .foregroundStyle(.secondary)
                }

                Spacer()
            }
            .padding()
        }
        .background(Color(.windowBackgroundColor))
        .navigationTitle(activity.name)
    }
}
