import SwiftUI

struct MilestoneDefinitionList: View {
    @ObservedObject var aspect: Aspect
    @EnvironmentObject var document: FeaturesDocument
    @State private var isAddingNewMilestone = false
    @State private var editedDefinitions: [MilestoneDefinition] = []

    private let visibleRows = 6

    private var totalEffort: Int {
        editedDefinitions.reduce(0) { $0 + $1.effort }
    }

    private var canAddMilestone: Bool {
        totalEffort < 100
    }

    var body: some View {
        GroupBox {
            VStack(spacing: 0) {
                HStack {
                    Text("Milestone Definitions")
                        .font(.headline)
                    Spacer()
                    Button(action: {
                        addNewMilestone()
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
                .background(Color.gray.opacity(0.1))
                
                List {
                    ForEach(editedDefinitions.indices, id: \.self) { index in
                        let definitionBinding = Binding<MilestoneDefinition>(
                            get: { editedDefinitions[index] },
                            set: { newValue in
                                updateMilestoneDefinition(at: index, with: newValue)
                            }
                        )
                        MilestoneDefinitionRow(definition: definitionBinding, aspect: aspect)
                            .swipeActions(edge: .trailing, allowsFullSwipe: true) {
                                Button(role: .destructive) {
                                    deleteMilestoneDefinition(at: index)
                                } label: {
                                    Label("Delete", systemImage: "trash")
                                }
                            }
                    }
                }
                .listStyle(.plain)
                .frame(height: CGFloat(visibleRows) * 32)
                .background(RoundedRectangle(cornerRadius: 8)
                    .stroke(Color.platformSeparatorColor, lineWidth: 1))
                
                HStack {
                    if editedDefinitions.isEmpty {
                        Button(action: {
                            addDefaultMilestones()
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
        }
        .onAppear {
            loadDefinitions()
        }
        .onChange(of: aspect.info?.milestoneDefinitions) {
            loadDefinitions()
        }
    }
    
    private func loadDefinitions() {
        editedDefinitions = aspect.info?.milestoneDefinitions ?? []
    }
    
    private func addNewMilestone() {
        if canAddMilestone {
            var newDefinitions = editedDefinitions
            newDefinitions.append(MilestoneDefinition(name: "New Milestone", effort: 0))
            updateDefinitions(newDefinitions)
        }
    }
    
    private func updateMilestoneDefinition(at index: Int, with newValue: MilestoneDefinition) {
        var currentDefinitions = editedDefinitions
        let currentEffort = currentDefinitions.reduce(0) { $0 + $1.effort } - currentDefinitions[index].effort
        if currentEffort + newValue.effort <= 100 {
            currentDefinitions[index] = newValue
            updateDefinitions(currentDefinitions)
        }
    }
    
    private func deleteMilestoneDefinition(at index: Int) {
        var currentDefinitions = editedDefinitions
        currentDefinitions.remove(at: index)
        updateDefinitions(currentDefinitions)
    }
    
    private func addDefaultMilestones() {
        updateDefinitions(MilestoneDefinition.defaultMilestones)
    }
    
    private func updateDefinitions(_ definitions: [MilestoneDefinition]) {
        aspect.objectWillChange.send()
        aspect.info?.milestoneDefinitions = definitions
        editedDefinitions = definitions
    }
}
