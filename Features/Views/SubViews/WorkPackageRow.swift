import SwiftUI

struct WorkPackageRow: View {
    @Binding var workPackage: WorkPackage
    
    var body: some View {
        HStack {
            TextField("Name", text: $workPackage.name)
                .textFieldStyle(.plain)
                .frame(maxWidth: .infinity, alignment: .leading)
            
            TextField("", text: Binding(
                get: { workPackage.initials ?? "" },
                set: { workPackage.initials = $0 }
            ))
            .textFieldStyle(.plain)
            .frame(width: 80)
            
            Text("\(workPackage.featureSeqs.count)")
                .frame(width: 80)
        }
    }
}
