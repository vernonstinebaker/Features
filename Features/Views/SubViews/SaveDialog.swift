import SwiftUI

struct SaveDialog: View {
    @Environment(\.dismiss) private var dismiss
    let document: FeaturesDocument
    let onSave: () -> Void
    let onDiscard: () -> Void
    
    var body: some View {
        VStack(spacing: 16) {
            Text("Do you want to save the changes you made?")
                .font(.headline)
            
            Text("Your changes will be lost if you don't save them.")
                .font(.subheadline)
                .foregroundColor(.secondary)
            
            HStack(spacing: 12) {
                Button("Don't Save") {
                    onDiscard()
                    dismiss()
                }
                .keyboardShortcut(.cancelAction)
                
                Button("Cancel") {
                    dismiss()
                }
                
                Button("Save") {
                    onSave()
                    dismiss()
                }
                .keyboardShortcut(.defaultAction)
                .buttonStyle(.borderedProminent)
            }
        }
        .padding()
        .frame(width: 400)
    }
}



