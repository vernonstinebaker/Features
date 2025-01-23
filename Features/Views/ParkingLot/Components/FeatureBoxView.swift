import SwiftUI

struct FeatureBoxView: View {
    @ObservedObject var feature: Feature
    @State private var isEditingProgress: Bool = false
    @State private var editedName: String = ""
  
    private static let dateFormatter: DateFormatter = {
        let formatter = DateFormatter()
        formatter.dateFormat = "MM/yy"
        return formatter
    }()
    
    var body: some View {
        VStack(spacing: 0) {
            TextEditor(text: $feature.name)
                .font(.headline)
                .foregroundColor(.black)
                .padding(10)
                .background(Color.clear)
                .cornerRadius(ViewConstants.cornerRadius)
                .multilineTextAlignment(.center)
                .scrollContentBackground(.hidden)
                .frame(maxHeight: 155)
                .onReceive(feature.$name) { newValue in
                    self.editedName = newValue
                }
                .onChange(of: editedName) {
                    feature.name = editedName
                    feature.objectWillChange.send()
                }
            
            FeatureProgressView(progress: $feature.progress, isEditing: $isEditingProgress)
                .onChange(of: feature.progress) {
                    feature.invalidateProgress()
                }
            
            Text(Self.dateFormatter.string(from: feature.dueDate))
                .font(.caption)
                .bold()
                .foregroundColor(.black)
                .frame(height: 30)
            
            Spacer()
        }
        .background(backgroundColor)
        .border(Color.black, width: ViewConstants.borderWidth)
        .cornerRadius(ViewConstants.cornerRadius)
        .frame(width: ViewConstants.width, height: ViewConstants.height)
        .contentShape(Rectangle())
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
