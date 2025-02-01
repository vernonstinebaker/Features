import SwiftUI

struct AspectView: View {
    @ObservedObject var aspect: Aspect
    @FocusState private var nameFieldIsFocused: Bool

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 20) {
                GroupBox {
                    VStack(alignment: .leading, spacing: 12) {
                        FormField(title: "Name", text: $aspect.name)
                            .focused($nameFieldIsFocused)
                    }
                    .padding(.vertical, 8)
                } label: {
                    Text("General Information")
                        .font(.headline)
                        .foregroundStyle(.secondary)
                }

                GroupBox {
                    VStack(alignment: .leading, spacing: 12) {
                        FormField(title: "Subject", text: .init(
                            get: { aspect.info?.subjectName ?? "Subject Area" },
                            set: { newValue in
                                if aspect.info == nil {
                                    aspect.info = AspectInfo()
                                }
                                aspect.info?.subjectName = newValue
                            }
                        ))

                        FormField(title: "Activity", text: .init(
                            get: { aspect.info?.activityName ?? "Business Activity" },
                            set: { newValue in
                                if aspect.info == nil {
                                    aspect.info = AspectInfo()
                                }
                                aspect.info?.activityName = newValue
                            }
                        ))

                        FormField(title: "Feature", text: .init(
                            get: { aspect.info?.featureName ?? "Feature" },
                            set: { newValue in
                                if aspect.info == nil {
                                    aspect.info = AspectInfo()
                                }
                                aspect.info?.featureName = newValue
                            }
                        ))

                        FormField(title: "Milestone", text: .init(
                            get: { aspect.info?.milestoneName ?? "Milestone" },
                            set: { newValue in
                                if aspect.info == nil {
                                    aspect.info = AspectInfo()
                                }
                                aspect.info?.milestoneName = newValue
                            }
                        ))
                    }
                    .padding(.vertical, 8)
                } label: {
                    Text("Aspect Information")
                        .font(.headline)
                        .foregroundStyle(.secondary)
                }

                MilestoneDefinitionListView(aspect: aspect)

                Spacer()
            }
            .padding()
        }
        .background(Color(.windowBackgroundColor))
        .navigationTitle(aspect.name)
        .onAppear {
            if aspect.info == nil {
                aspect.info = AspectInfo()
            }
            // Set focus to the Name field on appear
            DispatchQueue.main.async {
                nameFieldIsFocused = true
            }
        }
    }
}
