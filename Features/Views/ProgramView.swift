import SwiftUI

struct ProgramView: View {
    @ObservedObject var program: Program
    
    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 20) {
                // General Information Section
                GroupBox {
                    VStack(alignment: .leading, spacing: 12) {
                        TextField("Name", text: $program.name)
                            .textFieldStyle(.roundedBorder)
                    }
                    .padding(.vertical, 8)
                } label: {
                    Text("General Information")
                        .font(.headline)
                        .foregroundStyle(.secondary)
                }
                
                Spacer()
            }
            .padding()
        }
        .background(Color(.windowBackgroundColor))
    }
}
