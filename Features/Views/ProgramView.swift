import SwiftUI

struct ProgramView: View {
    @ObservedObject var program: Program
    @EnvironmentObject var document: FeaturesDocument

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 20) {
                GroupBox {
                    VStack(alignment: .leading, spacing: 12) {
                        FormField(title: "Name", text: $program.name)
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
        .background(Color.platformWindowBackground)
    }
}
