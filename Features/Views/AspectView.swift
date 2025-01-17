import SwiftUI

struct AspectView: View {
    @ObservedObject var aspect: Aspect

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 20) {
                // General Information Section
                GroupBox {
                    VStack(alignment: .leading, spacing: 12) {
                        TextField("Name", text: $aspect.name)
                            .textFieldStyle(.roundedBorder)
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
                        TextField("Subject", text: .init(
                            get: { info.subjectName },
                            set: { newValue in
                                let updatedInfo = aspect.info ?? AspectInfo()
                                updatedInfo.subjectName = newValue
                                aspect.info = updatedInfo
                            }
                        ))
                        .textFieldStyle(.roundedBorder)

                        TextField("Activity", text: .init(
                            get: { info.activityName },
                            set: { newValue in
                                let updatedInfo = aspect.info ?? AspectInfo()
                                updatedInfo.activityName = newValue
                                aspect.info = updatedInfo
                            }
                        ))
                        .textFieldStyle(.roundedBorder)

                        TextField("Feature", text: .init(
                            get: { info.featureName },
                            set: { newValue in
                                let updatedInfo = aspect.info ?? AspectInfo()
                                updatedInfo.featureName = newValue
                                aspect.info = updatedInfo
                            }
                        ))
                        .textFieldStyle(.roundedBorder)

                        TextField("Milestone", text: .init(
                            get: { info.milestoneName },
                            set: { newValue in
                                let updatedInfo = aspect.info ?? AspectInfo()
                                updatedInfo.milestoneName = newValue
                                aspect.info = updatedInfo
                            }
                        ))
                        .textFieldStyle(.roundedBorder)
                    }
                    .padding(.vertical, 8)
                } label: {
                    Text("Aspect Information")
                        .font(.headline)
                        .foregroundStyle(.secondary)
                }

                // Milestone Definitions Section
                MilestoneDefinitionList(aspect: aspect)

                Spacer()
            }
            .padding()
        }
        .background(Color(.windowBackgroundColor))
        .navigationTitle(aspect.name)
    }
}
