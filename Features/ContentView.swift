import SwiftUI

struct ContentView: View {
    @ObservedObject var document: FeaturesDocument
    @State private var selectedNode: FDDNode?

    var body: some View {
        NavigationSplitView {
            if document.rootNode == nil {
                List {
                    Section("Create Root Node") {
                        Button(action: {
                            document.createRootNode(rootNodeType: .program)
                        }) {
                            Label("Program", systemImage: "folder.badge.plus")
                        }
                        .accessibilityIdentifier("programButton")
                        
                        Button(action: {
                            document.createRootNode(rootNodeType: .project)
                        }) {
                            Label("Project", systemImage: "folder.badge.plus")
                        }
                        .accessibilityIdentifier("projectButton")
                    }
                }
                .listStyle(.sidebar)
                .accessibilityIdentifier("fddiTreeList")
                .frame(minWidth: 200)

            } else {
            
                TreeView(node: document.rootNode!, selectedNode: $selectedNode, document: document)
                    .navigationTitle("FDD Tree")
                    .onAppear {
                        selectedNode = document.rootNode
                    }
            }
        } detail: {
            if let selectedNode = selectedNode {
                ViewManager(node: selectedNode, selectedNode: $selectedNode)
                    .environmentObject(document)
            } else {
                Text("Select a node to view details")
            }
        }
        .environmentObject(document)
        .onChange(of: selectedNode) {
            document.selectedNode = selectedNode 
        }
    }
}
