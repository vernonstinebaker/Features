import SwiftUI

struct MilestoneDefinitionList: View {
    @ObservedObject var aspect: Aspect
    private let visibleRows = 6
    
    private var totalEffort: Int {
        aspect.info?.milestoneDefinitions?.reduce(0) { $0 + $1.effort } ?? 0
    }
    
    private var canAddMilestone: Bool {
        totalEffort < 100
    }
    
    var body: some View {
        GroupBox {
            VStack(spacing: 0) {
                // Header with "New Milestone" button
                HStack {
                    Text("Milestone Definitions")
                        .font(.headline)
                    Spacer()
                    Button(action: addNewMilestone) {
                        HStack {
                            Image(systemName: "plus.circle.fill")
                                .foregroundColor(canAddMilestone ? .accentColor : .gray)
                            Text("New Milestone")
                                .foregroundColor(canAddMilestone ? .accentColor : .gray)
                        }
                    }
                    .disabled(!canAddMilestone)
                }
                .padding(.bottom, 8)
                
                // Column Headers
                HStack {
                    Text("Name")
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                        .frame(maxWidth: .infinity, alignment: .leading)
                    Text("Effort")
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                        .frame(width: 80, alignment: .trailing)
                    Text("")
                        .frame(width: 30)
                }
                .padding(.horizontal, 8)
                .padding(.vertical, 6)
                .background(Color(.separatorColor).opacity(0.1))
                
                // Milestone Definitions List
                ScrollView {
                    VStack(spacing: 0) {
                        ForEach(0..<max(visibleRows, aspect.info?.milestoneDefinitions?.count ?? 0), id: \.self) { index in
                            if let definitions = aspect.info?.milestoneDefinitions,
                               index < definitions.count {
                                // Safely create a non-optional Binding<MilestoneDefinition>
                                let definitionBinding = Binding<MilestoneDefinition>(
                                    get: { definitions[index] },
                                    set: { newValue in
                                        let updatedAspect = aspect
                                        if updatedAspect.info == nil {
                                            updatedAspect.info = AspectInfo()
                                        }
                                        if updatedAspect.info?.milestoneDefinitions == nil {
                                            updatedAspect.info?.milestoneDefinitions = []
                                        }
                                        
                                        let currentEffort = totalEffort - (updatedAspect.info?.milestoneDefinitions?[index].effort ?? 0)
                                        if currentEffort + newValue.effort <= 100 {
                                            updatedAspect.info?.milestoneDefinitions?[index] = newValue
                                            aspect.info = updatedAspect.info
                                        }
                                    }
                                )
                                GenericRow(content: {
                                    MilestoneDefinitionRow(definition: definitionBinding)
                                }, onDelete: {
                                    deleteMilestoneDefinition(at: index)
                                })
                            } else {
                                EmptyRow()
                            }
                        }
                    }
                }
                .frame(height: CGFloat(visibleRows) * 32)
                .background(RoundedRectangle(cornerRadius: 8)
                    .stroke(Color(.separatorColor), lineWidth: 1))
                
                // Footer with "Add Default Development Milestones" button and total effort
                HStack {
                    if aspect.info?.milestoneDefinitions?.isEmpty ?? true {
                        Button(action: addDefaultMilestones) {
                            HStack {
                                Image(systemName: "plus.circle.fill")
                                    .foregroundColor(canAddMilestone ? .accentColor : .gray)
                                Text("Add Default Development Milestones")
                                    .foregroundColor(canAddMilestone ? .accentColor : .gray)
                            }
                        }
                        .disabled(!canAddMilestone)
                    }
                    
                    Spacer()
                    Text("Total effort: \(totalEffort)")
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                }
                .padding(.top, 8)
            }
            .padding(.vertical, 8)
        } label: {
            Text("Milestone Definitions")
                .font(.headline)
                .foregroundStyle(.secondary)
        }
    }
    
    private func addNewMilestone() {
        guard canAddMilestone else { return }
        
        let updatedAspect = aspect
        if updatedAspect.info == nil {
            updatedAspect.info = AspectInfo()
        }
        if updatedAspect.info?.milestoneDefinitions == nil {
            updatedAspect.info?.milestoneDefinitions = []
        }
        
        updatedAspect.info?.milestoneDefinitions?.append(
            MilestoneDefinition(name: "New Milestone", effort: 0)
        )
        aspect.info = updatedAspect.info
    }
    
    private func addDefaultMilestones() {
        guard canAddMilestone else { return }
        
        let updatedAspect = aspect
        if updatedAspect.info == nil {
            updatedAspect.info = AspectInfo()
        }
        updatedAspect.info?.addDefaultMilestones()
        aspect.info = updatedAspect.info
    }
    
    private func deleteMilestoneDefinition(at index: Int) {
        let updatedAspect = aspect
        updatedAspect.info?.milestoneDefinitions?.remove(at: index)
        aspect.info = updatedAspect.info
    }
}
