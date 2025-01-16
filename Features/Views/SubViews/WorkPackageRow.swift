import SwiftUI

struct WorkPackageRow: View {
    @Binding var workPackage: WorkPackage
    let onDelete: () -> Void
    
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
            
            Button(action: onDelete) {
                Image(systemName: "minus.circle.fill")
                    .foregroundColor(.red)
            }
            .buttonStyle(.plain)
            .frame(width: 30)
        }
        .padding(.horizontal, 8)
        .padding(.vertical, 6)
        .background(Color(.textBackgroundColor))
        .overlay(
            Rectangle()
                .frame(height: 1)
                .foregroundColor(Color(.separatorColor))
                .opacity(0.3),
            alignment: .bottom
        )
    }
}

struct EmptyWorkPackageRow: View {
    var body: some View {
        HStack {
            Text("")
                .frame(maxWidth: .infinity, alignment: .leading)
            Text("")
                .frame(width: 80)
            Text("")
                .frame(width: 80)
            Text("")
                .frame(width: 30)
        }
        .padding(.horizontal, 8)
        .padding(.vertical, 6)
        .background(Color(.textBackgroundColor))
        .overlay(
            Rectangle()
                .frame(height: 1)
                .foregroundColor(Color(.separatorColor))
                .opacity(0.3),
            alignment: .bottom
        )
    }
}

