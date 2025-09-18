import SwiftUI

struct WorkPackageList: View {
    @ObservedObject var project: Project
    @EnvironmentObject var uiState: UIState
    @EnvironmentObject var document: FeaturesDocument
    private let visibleRows = 6
    
    var body: some View {
        VStack(spacing: 0) {
            headerView
            columnHeaders
            workPackageList
        }
    }
    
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
    
    private var columnHeaders: some View {
        HStack {
            Text("Name")
                .font(.subheadline)
                .foregroundStyle(.secondary)
                .frame(maxWidth: .infinity, alignment: .leading)
            Text("Initials")
                .font(.subheadline)
                .foregroundStyle(.secondary)
                .frame(width: 60, alignment: .center)
            Text("Features")
                .font(.subheadline)
                .foregroundStyle(.secondary)
                .frame(width: 60, alignment: .trailing)
            Text("")
                .frame(width: 30)
        }
        .padding(.horizontal, 8)
        .padding(.vertical, 6)
        .background(Color.platformSeparatorColor.opacity(0.1))
    }
    
    private var workPackageList: some View {
        List {
            if let workPackages = project.workPackages {
                ForEach(workPackages) { workPackage in
                    WorkPackageRow(workPackage: Binding(
                        get: { workPackage },
                        set: { updatedWorkPackage in
                            if let index = project.workPackages?.firstIndex(where: { $0.id == updatedWorkPackage.id }) {
                                project.workPackages?[index] = updatedWorkPackage
                            }
                        }
                    ))
                    .swipeActions(edge: .trailing, allowsFullSwipe: true) {
                        Button(role: .destructive) {
                            if let index = project.workPackages?.firstIndex(where: { $0.id == workPackage.id }) {
                                let deletedWorkPackage = project.workPackages![index]
                                project.deleteWorkPackage(at: index)
                                document.undoManager?.registerUndo(withTarget: project) { target in
                                    if target.workPackages == nil {
                                        target.workPackages = []
                                    }
                                    target.workPackages?.insert(deletedWorkPackage, at: index)
                                }
                            }
                        } label: {
                            Label("Delete", systemImage: "trash")
                        }
                    }
                }
            }
        }
        .listStyle(.plain)
        .frame(height: CGFloat(visibleRows) * 32)
        .padding(.horizontal, 8)
        .background(RoundedRectangle(cornerRadius: 8)
            .stroke(Color.platformSeparatorColor, lineWidth: 1))
    }
    
    private func addWorkPackage() {
        let newWorkPackage = WorkPackage(
            name: "New Work Package",
            initials: "",
            featureSeqs: []
        )
        project.addWorkPackage(newWorkPackage)
        document.undoManager?.registerUndo(withTarget: project) { target in
            target.workPackages?.removeAll(where: { $0.id == newWorkPackage.id })
        }
    }
}
