import SwiftUI

struct MilestoneDefinitionRow: View {
    @Binding var definition: MilestoneDefinition
    @FocusState private var focusedField: Field?
    @ObservedObject var aspect: Aspect
    @EnvironmentObject var document: FeaturesDocument
    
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
            
            LimitedNumericTextField(
                value: $definition.effort,
                range: getValidRange()
            )
            .textFieldStyle(.plain)
            .frame(width: 80)
            .multilineTextAlignment(.trailing)
            .focused($focusedField, equals: .effort)
            .onSubmit {
                focusedField = nil
            }
        }
    }
    
    private func getValidRange() -> ClosedRange<Int> {
        if let milestoneDefinitions = aspect.info?.milestoneDefinitions {
            let currentEffort = milestoneDefinitions.reduce(0) { $0 + ($1.id == definition.id ? 0 : $1.effort) }
            let remainingEffort = max(0, 100 - currentEffort)
            return 0...remainingEffort
        }
        return 0...100
    }
}
