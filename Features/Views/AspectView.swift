import SwiftUI

struct AspectView: View {
    @ObservedObject var aspect: Aspect

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 20) {
                // General Information Section
                GroupBox {
                    VStack(alignment: .leading, spacing: 12) {
                        FormField(title: "Name", text: $aspect.name)
                    }
                    .padding(.vertical, 8)
                } label: {
                    Text("General Information")
                        .font(.headline)
                        .foregroundStyle(.secondary)
                }

                // Aspect Information Section
                GroupBox {
                    let info = aspect.info ?? AspectInfo()
                    VStack(alignment: .leading, spacing: 12) {
                        FormField(title: "Subject", text: .init(
                            get: { info.subjectName },
                            set: { newValue in
                                let updatedInfo = aspect.info ?? AspectInfo()
                                updatedInfo.subjectName = newValue
                                aspect.info = updatedInfo
                            }
                        ))

                        FormField(title: "Activity", text: .init(
                            get: { info.activityName },
                            set: { newValue in
                                let updatedInfo = aspect.info ?? AspectInfo()
                                updatedInfo.activityName = newValue
                                aspect.info = updatedInfo
                            }
                        ))

                        FormField(title: "Feature", text: .init(
                            get: { info.featureName },
                            set: { newValue in
                                let updatedInfo = aspect.info ?? AspectInfo()
                                updatedInfo.featureName = newValue
                                aspect.info = updatedInfo
                            }
                        ))

                        FormField(title: "Milestone", text: .init(
                            get: { info.milestoneName },
                            set: { newValue in
                                let updatedInfo = aspect.info ?? AspectInfo()
                                updatedInfo.milestoneName = newValue
                                aspect.info = updatedInfo
                            }
                        ))
                    }
                    .padding(.vertical, 8)
                } label: {
                    Text("Aspect Information")
                        .font(.headline)
                        .foregroundStyle(.secondary)
                }

                // Milestone Definitions Section
                MilestoneDefinitionList(aspect: $aspect)

                Spacer()
            }
            .padding()
        }
        .background(Color(.windowBackgroundColor))
        .navigationTitle(aspect.name)
         .onAppear {
             print("AspectView \(aspect.name) ")
         }
    }
}
