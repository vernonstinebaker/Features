import SwiftUI

struct WorkPackageList: View {
    @ObservedObject var project: Project
    private let visibleRows = 6
    
    var body: some View {
        VStack(spacing: 0) {
            headerView
            columnHeaders
            workPackageList
        }
    }
    
    // Header View
    private var headerView: some View {
        HStack {
            Text("Work Packages")
                .font(.headline)
            Spacer()
            Button(action: addWorkPackage) {
                HStack {
                    Image(systemName: "plus.circle.fill")
                        .foregroundColor(.accentColor)
                    Text("New Work Package")
                        .foregroundColor(.accentColor)
                }
            }
        }
        .padding(.bottom, 8)
    }
    
    // Column Headers
    private var columnHeaders: some View {
        HStack {
            Text("Name")
                .font(.subheadline)
                .foregroundStyle(.secondary)
                .frame(maxWidth: .infinity, alignment: .leading)
            Text("Initials")
                .font(.subheadline)
                .foregroundStyle(.secondary)
                .frame(width: 80)
            Text("Features")
                .font(.subheadline)
                .foregroundStyle(.secondary)
                .frame(width: 80)
            Text("")
                .frame(width: 30)
        }
        .padding(.horizontal, 8)
        .padding(.vertical, 6)
        .background(Color(.separatorColor).opacity(0.1))
    }
    
    // Work Package List
    private var workPackageList: some View {
        List {
            if let workPackages = project.workPackages {
                ForEach(workPackages.indices, id: \.self) { index in
                    let workPackageBinding = Binding<WorkPackage>(
                        get: { workPackages[index] },
                        set: { project.workPackages?[index] = $0 }
                    )
                    WorkPackageRow(workPackage: workPackageBinding)
                        .swipeActions {
                            Button(role: .destructive) {
                                project.deleteWorkPackage(at: index)
                            } label: {
                                Label("Delete", systemImage: "trash")
                            }
                        }
                }
            } else {
                EmptyView()
            }
        }
        .listStyle(.plain)
        .frame(height: CGFloat(visibleRows) * 32)
        .background(RoundedRectangle(cornerRadius: 8)
            .stroke(Color(.separatorColor), lineWidth: 1))
    }
    
    // Add Work Package
    private func addWorkPackage() {
        let newWorkPackage = WorkPackage(
            name: "New Work Package",
            initials: "",
            featureSeqs: []
        )
        project.addWorkPackage(newWorkPackage)
    }
}
