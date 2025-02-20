import SwiftUI

struct WorkPackageRow: View {
    @Binding var workPackage: WorkPackage
    @FocusState private var focusedField: Field?
    @EnvironmentObject var document: FeaturesDocument

    enum Field: Hashable {
        case name
        case initials
    }

    var body: some View {
        HStack {
            TextField("Name", text: $workPackage.name)
                .textFieldStyle(.plain)
                .frame(maxWidth: .infinity, alignment: .leading)
                .focused($focusedField, equals: .name)
                .onSubmit {
                    focusedField = .initials
                }
                .onAppear {
                    if focusedField == nil {
                        focusedField = .name
                    }
                }

            TextField("", text: Binding(
                get: { workPackage.initials ?? "" },
                set: { workPackage.initials = $0.isEmpty ? nil : $0 }
            ))
            .textFieldStyle(.plain)
            .frame(width: 60, alignment: .center)
            .focused($focusedField, equals: .initials)
            .onSubmit {
                focusedField = nil
            }

            Text("\(workPackage.featureSeqs.count)")
                .frame(width: 60, alignment: .trailing)
        }
        .onChange(of: focusedField) {
            if focusedField == .name {
            } else if focusedField == .initials {
            } else {
            }
        }
    }
}
