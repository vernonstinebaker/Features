import SwiftUI

struct FeatureBoxView: View {
    @ObservedObject var feature: Feature
    
    private var currentProgress: Progress? {
        feature.calculateProgress() // Dynamic calculation like TreeView
    }

    private static let dateFormatter: DateFormatter = {
        let formatter = DateFormatter()
        formatter.dateFormat = "MM/yy"
        return formatter
    }()

    var body: some View {
        VStack(spacing: 0) {
            TextEditor(text: Binding(
                get: { feature.name },
                set: { newValue in
                    feature.name = newValue
                }
            ))
                .font(.headline)
                .foregroundColor(.black)
                .padding(10)
                .background(Color.clear)
                .cornerRadius(ViewConstants.cornerRadius)
                .multilineTextAlignment(.center)
                .scrollContentBackground(.hidden)
                .frame(maxHeight: 155)
                .onReceive(feature.$name) { _ in
                    feature.objectWillChange.send()
                }
            
            FeatureProgressView(progress: currentProgress)
                .onChange(of: feature._nodeProgress) {
//                    feature.invalidateProgress()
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
        guard let progress = currentProgress else {
            return Color(red: 0.68, green: 0.85, blue: 0.90) // Default blue
        }
        
        // Priority order matters here
        if progress.total > 0 && progress.completed == progress.total {
            return Color(red: 0.70, green: 0.90, blue: 0.70) // Green - 100% complete
        } else if feature.isPastDue {
            return Color(red: 0.98, green: 0.70, blue: 0.70) // Red - overdue
        } else if progress.completed == 0 {
            return Color.white // White - 0% complete and not overdue
        } else {
            return Color(red: 0.68, green: 0.85, blue: 0.90) // Blue - in progress
        }
    }
}
