import SwiftUI

struct ProgramView: View {
    @ObservedObject var program: Program
    
    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 20) {
                // General Information Section
                GroupBox("General Information") {
                    VStack(alignment: .leading, spacing: 12) {
                        TextField("Name", text: $program.name)
                            .textFieldStyle(.roundedBorder)
                    }
                    .padding(.vertical, 8)
                }
                
                Spacer()
            }
            .padding()
        }
        .background(Color(.windowBackgroundColor))
    }
}
