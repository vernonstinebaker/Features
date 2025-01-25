import SwiftUI

struct MilestoneDefinitionList: View {
    @ObservedObject var aspect: Aspect
    @State private var focusNewDefinition = false
    private let visibleRows = 6
    
    private var totalEffort: Int {
        aspect.info?.milestoneDefinitions?.reduce(0) { $0 + $1.effort } ?? 0
    }
    
    private var canAddMilestone: Bool {
        let currentTotal = totalEffort
        return currentTotal < 100
    }
    
    var body: some View {
        GroupBox {
            VStack(spacing: 0) {
                HStack {
                    Text("Milestone Definitions")
                        .font(.headline)
                    Spacer()
                    Button(action: {
                        if aspect.info == nil {
                            aspect.info = AspectInfo()
                        }
                        if canAddMilestone {
                            aspect.addNewMilestone()
                            focusNewDefinition = true
                        }
                    }) {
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
                
                List {
                    if let definitions = aspect.info?.milestoneDefinitions {
                        ForEach(Array(definitions.enumerated()), id: \.offset) { index, definition in
                            let definitionBinding = Binding<MilestoneDefinition>(
                                get: { definitions[index] },
                                set: { newValue in
                                    // Only update if the total effort would not exceed 100
                                    let currentTotal = totalEffort - definition.effort + newValue.effort
                                    if currentTotal <= 100 {
                                        aspect.updateMilestoneDefinition(at: index, with: newValue)
                                    }
                                }
                            )
                            MilestoneDefinitionRow(definition: definitionBinding)
                                .swipeActions(edge: .trailing, allowsFullSwipe: true) {
                                    Button(role: .destructive) {
                                        aspect.deleteMilestoneDefinition(at: index)
                                    } label: {
                                        Label("Delete", systemImage: "trash")
                                    }
                                }
                        }
                    }
                }
                .listStyle(.plain)
                .frame(height: CGFloat(visibleRows) * 32)
                .background(RoundedRectangle(cornerRadius: 8)
                    .stroke(Color(.separatorColor), lineWidth: 1))
                
                HStack {
                    if aspect.info?.milestoneDefinitions?.isEmpty ?? true {
                        Button(action: {
                            if aspect.info == nil {
                                aspect.info = AspectInfo()
                            }
                            aspect.addDefaultMilestones()
                        }) {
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
}
