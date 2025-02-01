import SwiftUI

class WorkPackageRowViewModel: ObservableObject {
    @Published var workPackage: WorkPackage
    
    init(workPackage: WorkPackage) {
         self.workPackage = workPackage
    }
}

struct WorkPackageRowView: View {
    @ObservedObject var workPackageRow: WorkPackageRowViewModel
     @EnvironmentObject var appState: AppState

     @FocusState private var focusedField: Field?

    enum Field: Hashable {
        case name
        case initials
    }
    
    var body: some View {
        HStack {
            TextField("Name", text: Binding(
                get: { workPackageRow.workPackage.name },
                set: { workPackageRow.workPackage.name = $0 }
            ))
                .textFieldStyle(.plain)
                .frame(maxWidth: .infinity, alignment: .leading)
                .focused($focusedField, equals: .name)
                .onSubmit {
                    focusedField = .initials
                }
                .onAppear {
                    // Set initial focus if needed
                    if focusedField == nil {
                        focusedField = .name
                    }
                }

            TextField("", text: Binding(
                get: { workPackageRow.workPackage.initials ?? "" },
                set: { workPackageRow.workPackage.initials = $0.isEmpty ? nil : $0 }
            ))
            .textFieldStyle(.plain)
            .frame(width: 80)
            .focused($focusedField, equals: .initials)
            .onSubmit {
                focusedField = nil // Resign focus after editing initials
            }

            Text("\(workPackageRow.workPackage.featureSeqs.count)")
                .frame(width: 80)
        }
        .onChange(of: focusedField) {
            // Handle tab key press manually
            if focusedField == .name {
                // Focus is on the name field
            } else if focusedField == .initials {
                // Focus is on the initials field
            } else {
                // Focus is lost
            }
        }
    }
}
