import SwiftUI

struct AspectView: View {
    @ObservedObject var aspect: Aspect
    @EnvironmentObject var document: FeaturesDocument
    @FocusState private var nameFieldIsFocused: Bool

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 20) {
                GroupBox {
                    VStack(alignment: .leading, spacing: 12) {
                        TextField("Name", text: $aspect.name)
                            .focused($nameFieldIsFocused)
                    }
                    .padding(.vertical, 8)
                }
                
                GroupBox {
                    VStack(alignment: .leading, spacing: 12) {
                        TextField("Subject", text: .init(
                            get: { aspect.info?.subjectName ?? "Subject Area" },
                            set: { newValue in
                                if aspect.info == nil {
                                    aspect.info = AspectInfo()
                                }
                                aspect.info?.subjectName = newValue
                            }
                        ))
                        
                        TextField("Activity", text: .init(
                            get: { aspect.info?.activityName ?? "Business Activity" },
                            set: { newValue in
                                if aspect.info == nil {
                                    aspect.info = AspectInfo()
                                }
                                aspect.info?.activityName = newValue
                            }
                        ))
                        
                        TextField("Feature", text: .init(
                            get: { aspect.info?.featureName ?? "Feature" },
                            set: { newValue in
                                if aspect.info == nil {
                                    aspect.info = AspectInfo()
                                }
                                aspect.info?.featureName = newValue
                            }
                        ))
                        
                        TextField("Milestone", text: .init(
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
                }
                
                MilestoneDefinitionList(aspect: aspect)
                
                Spacer()
            }
            .padding()
        }
        .background(Color.platformWindowBackground)
        .navigationTitle(aspect.name)
        .onAppear {
            if aspect.info == nil {
                aspect.info = AspectInfo()
            }
            DispatchQueue.main.async {
                nameFieldIsFocused = true
            }
        }
    }
}
