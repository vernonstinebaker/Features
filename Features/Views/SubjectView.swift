import SwiftUI

struct SubjectView: View {
    @ObservedObject var subject: Subject

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 20) {
                // General Information Section
                GroupBox {
                    VStack(alignment: .leading, spacing: 12) {
                        FormField(title: "Name", text: $subject.name)
                        
                        FormField(
                            title: "Prefix",
                            text: Binding(
                                get: { subject.prefix ?? "" },
                                set: { newValue in
                                    subject.prefix = newValue.isEmpty ? nil : newValue
                                }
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
        .navigationTitle(subject.name)
    }
}
