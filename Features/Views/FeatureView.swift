import SwiftUI

struct FeatureView: View {
    @ObservedObject var feature: Feature
    @State private var isEditingMilestones: Bool = false
    
    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 20) {
                generalInformationSection
                workPackageSection
                if let aspect = feature.getParent(ofType: Aspect.self),
                   let definitions = aspect.info?.milestoneDefinitions,
                   !definitions.isEmpty {
                    milestonesSection
                }
            }
            .padding()
        }
        
    }
    
    private var generalInformationSection: some View {
        GroupBox {
            VStack(alignment: .leading, spacing: 12) {
                FormField(title: "Name", text: $feature.name)
                
                FormField(
                    title: "Owner Initials",
                    text: Binding(
                        get: { feature.initials ?? "" },
                        set: { feature.initials = $0.isEmpty ? nil : $0 }
                    ),
                    isOptional: true
                )
            }
            .padding(.vertical, 8)
        } label: {
            Text("General Information")
                .font(.headline)
                .foregroundStyle(.secondary)
        }
    }
    
    private var workPackageSection: some View {
        Group {
            if let project = feature.getParent(ofType: Project.self),
               let workPackages = project.workPackages {
                GroupBox {
                    Picker("Work Package", selection: Binding(
                        get: { feature.workPackageId },
                        set: { newValue in
                            let oldValue = feature.workPackageId
                            
                            updateWorkPackageSelection(newValue, in: project)
                            
                            if let undoManager = UndoManagerSingleton.shared.undoManager {
                                undoManager.registerUndo(withTarget: feature) { target in
                                    // Restore the old value and update relationships
                                    target.workPackageId = oldValue
                                    if let project = target.getParent(ofType: Project.self) {
                                        updateWorkPackageSelection(oldValue, in: project)
                                    }
                                }
                            }
                        }
                    )) {
                        Text("None").tag(nil as UUID?)
                        ForEach(workPackages) { workPackage in
                            Text(workPackage.name).tag(workPackage.id as UUID?)
                        }
                    }
                    .padding(.vertical, 8)
                } label: {
                    Text("Work Package")
                        .font(.headline)
                        .foregroundStyle(.secondary)
                }
            }
        }
    }
    
    private var milestonesSection: some View {
        GroupBox {
            VStack(spacing: 0) {
                // Header with "Milestones" title
                HStack {
                    Text("Milestones")
                        .font(.headline)
                    Spacer()
                }
                .padding(.bottom, 8)
                
                // Column Headers
                HStack {
                    Text("Name")
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                        .frame(maxWidth: .infinity, alignment: .leading)
                    Text("Planned")
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                        .frame(width: 120)
                    Text("Actual")
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                        .frame(width: 120)
                    Text("Complete")
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                        .frame(width: 80)
                }
                .padding(.horizontal, 8)
                .padding(.vertical, 6)
                .background(Color(.separatorColor).opacity(0.1))
                
                // Milestone Rows
                ScrollView {
                    VStack(spacing: 0) {
                        if let aspect = feature.getParent(ofType: Aspect.self),
                           let definitions = aspect.info?.milestoneDefinitions {
                            ForEach(definitions.indices, id: \.self) { index in
                                milestoneRow(for: index, definitions: definitions)
                                Divider()
                            }
                        }
                    }
                }
                .frame(maxHeight: .infinity) // Take up available space
                .background(RoundedRectangle(cornerRadius: 8)
                    .stroke(Color(.separatorColor), lineWidth: 1))
            }
            .padding(.vertical, 8)
        } label: {
            Text("Milestones")
                .font(.headline)
                .foregroundStyle(.secondary)
        }
    }
    
    private func milestoneRow(for index: Int, definitions: [MilestoneDefinition]) -> some View {
        MilestoneRow(
            feature: feature,
            definition: definitions[index],
            index: index
        )
    }
    
    private func updateWorkPackageSelection(_ newValue: UUID?, in project: Project) {
        if let oldId = feature.workPackageId {
            if let oldPackage = project.workPackages?.first(where: { $0.id == oldId }) {
                oldPackage.featureSeqs.removeAll { $0 == feature.id }
            }
        }
        
        // Add to new work package
        if let newId = newValue {
            if let newPackage = project.workPackages?.first(where: { $0.id == newId }) {
                if !newPackage.featureSeqs.contains(feature.id) {
                    newPackage.featureSeqs.append(feature.id)
                }
            }
        }
        
        // Update the feature's work package ID
        feature.workPackageId = newValue
        feature.objectWillChange.send()
    }
}
