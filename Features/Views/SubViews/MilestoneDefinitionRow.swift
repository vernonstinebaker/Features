import SwiftUI

struct MilestoneDefinitionRow: View {
    @Binding var definition: MilestoneDefinition
    @FocusState private var focusedField: Field?
    
    enum Field: Hashable {
        case name
        case effort
    }
    
    var body: some View {
        HStack {
            TextField("Name", text: $definition.name)
                .textFieldStyle(.plain)
                .frame(maxWidth: .infinity, alignment: .leading)
                .focused($focusedField, equals: .name)
                .onSubmit {
                    focusedField = .effort
                }
                .onAppear {
                    if focusedField == nil {
                        focusedField = .name
                    }
                }
            
            TextField("", value: $definition.effort, format: .number)
                .textFieldStyle(.plain)
                .frame(width: 80)
                .multilineTextAlignment(.trailing)
                .focused($focusedField, equals: .effort)
                .onSubmit {
                    focusedField = nil
                }
        }
    }
}
