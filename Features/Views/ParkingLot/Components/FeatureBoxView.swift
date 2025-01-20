import SwiftUI

struct FeatureBoxView: View {
    @ObservedObject var feature: Feature
    @State private var isEditingProgress: Bool = false
    @State private var isEditingDueDate: Bool = false
    
    var body: some View {
        VStack(spacing: 0) {
            // Feature Name
            TextEditor(text: $feature.name)
                .font(.headline)
                .foregroundColor(.black)
                .padding(10)
                .background(Color.clear)
                .cornerRadius(ViewConstants.cornerRadius)
                .multilineTextAlignment(.center)
                .scrollContentBackground(.hidden)
                .frame(maxHeight: 155)
            
            FeatureProgressView(progress: $feature.progress, isEditing: $isEditingProgress)
                .onChange(of: feature.progress) {
                    feature.invalidateProgress()
                }
            
            // Due Date
            FeatureDueDateView(dueDate: $feature.dueDate, isPresented: $isEditingDueDate)
                .onChange(of: feature.dueDate) {
                    feature.updateMilestones()
                }
            Spacer()
        }
        .background(backgroundColor)
        .border(Color.black, width: ViewConstants.borderWidth)
        .cornerRadius(ViewConstants.cornerRadius)
        .frame(width: ViewConstants.width, height: ViewConstants.height)
    }
    
    private var backgroundColor: Color {
        if feature.isPastDue && feature.progress?.completed ?? 0 < 100 {
            return Color(red: 0.98, green: 0.70, blue: 0.70)
        } else if feature.progress?.completed == 100 {
            return Color(red: 0.70, green: 0.90, blue: 0.70)
        } else {
            return Color(red: 0.68, green: 0.85, blue: 0.90)
        }
    }
}
