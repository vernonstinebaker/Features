import SwiftUI

struct SubjectView: View {
    @ObservedObject var subject: Subject

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 20) {
                // General Information Section
                GroupBox("General Information") {
                    VStack(alignment: .leading, spacing: 12) {
                        TextField("Name", text: $subject.name)
                            .textFieldStyle(.roundedBorder)
                        
                        TextField("Prefix", text: Binding(
                            get: { subject.prefix ?? "" },
                            set: { newValue in
                                subject.prefix = newValue.isEmpty ? nil : newValue
                            }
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
        .navigationTitle(subject.name)
    }
}
