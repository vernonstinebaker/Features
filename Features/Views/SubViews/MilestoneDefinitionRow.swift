import SwiftUI

struct MilestoneDefinitionRow: View {
    @Binding var definition: MilestoneDefinition
    
    var body: some View {
        HStack {
            TextField("Name", text: $definition.name)
                .textFieldStyle(.plain)
                .frame(maxWidth: .infinity, alignment: .leading)
            
            TextField("", value: $definition.effort, format: .number)
                .textFieldStyle(.plain)
                .frame(width: 80)
                .multilineTextAlignment(.trailing)
        }
    }
}
