import SwiftUI

struct FeatureProgressView: View {
    @Binding var progress: Progress?
    @Binding var isEditing: Bool // External Binding
    @FocusState private var internalIsEditing: Bool // Internal FocusState
    @State private var showTextField = false

    private var percentageText: String {
        if let progress = progress {
            return "\(Int((Double(progress.completed) / Double(progress.total)) * 100))%"
        } else {
            return "0%"
        }
    }

    var body: some View {
        GeometryReader { geometry in
            ZStack(alignment: .leading) {
                Rectangle()
                    .fill(Color.white)
                    .frame(height: ViewConstants.progressBarHeight)

                Rectangle()
                    .fill(Color.yellow.opacity(0.5))
                    .frame(
                        width: geometry.size.width * (progress != nil ? CGFloat(Double(progress!.completed) / Double(progress!.total)) : 0),
                        height: ViewConstants.progressBarHeight
                    )

                if showTextField {
                    TextField("", text: .constant(percentageText))
                        .frame(
                            width: geometry.size.width,
                            height: ViewConstants.progressBarHeight,
                            alignment: .center
                        )
                        .multilineTextAlignment(.center)
                        .font(.caption)
                        .bold()
                        .foregroundColor(.black)
                        .background(Color.white.opacity(0.8))
                        .focused($internalIsEditing) // Use internal FocusState
                        #if os(iOS)
                        .keyboardType(.numberPad)
                        #endif
                        .onSubmit {
                            showTextField = false
                            isEditing = false // Update external Binding
                        }
                } else {
                    Text(percentageText)
                        .frame(
                            width: geometry.size.width,
                            height: ViewConstants.progressBarHeight,
                            alignment: .center
                        )
                        .font(.caption)
                        .bold()
                        .foregroundColor(.black)
                        #if os(macOS)
                        .onTapGesture(count: 2) {
                            showTextField = true
                            isEditing = true // Update external Binding
                            internalIsEditing = true // Sync with internal FocusState
                        }
                        #else
                        .onTapGesture {
                            showTextField = true
                            isEditing = true // Update external Binding
                            internalIsEditing = true // Sync with internal FocusState
                        }
                        #endif
                }
            }
            .gesture(
                DragGesture()
                    .onChanged { value in
                        guard !showTextField else { return }
                        if let progress = progress {
                            let newProgress = min(max(0, value.location.x / geometry.size.width), 1)
                            self.progress?.completed = Int(newProgress * Double(progress.total))
                        }
                    }
            )
            .frame(height: ViewConstants.progressBarHeight)
            .overlay(
                RoundedRectangle(cornerRadius: ViewConstants.cornerRadius)
                    .stroke(Color.black, lineWidth: 0.5)
            )
            .cornerRadius(ViewConstants.cornerRadius)
        }
        .frame(height: ViewConstants.progressBarHeight)
        .onChange(of: isEditing) {
            internalIsEditing = isEditing
        }
        .onChange(of: internalIsEditing) { 
            isEditing = internalIsEditing
        }
    }
}
