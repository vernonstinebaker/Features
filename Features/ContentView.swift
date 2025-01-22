import SwiftUI

struct ContentView: View {
    @ObservedObject var document: FeaturesDocument

    var body: some View {
        NavigationSplitView {
            if document.appState.rootNode == nil {
                List {
                    Section("Create Root Node") {
                        Button(action: {
                            document.appState.createRootNode(rootNodeType: .program, document: document)
                        }) {
                            Label("Program", systemImage: "folder.badge.plus")
                        }
                        .accessibilityIdentifier("programButton")
                        
                        Button(action: {
                            document.appState.createRootNode(rootNodeType: .project, document: document)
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
            
                TreeView(node: document.appState.rootNode!, document: document)
                    .navigationTitle("FDD Tree")
                    .onAppear {
                        document.appState.selectNode(node: document.appState.rootNode)
                    }
            }
        } detail: {
            if let selectedNode = document.appState.selectedNode {
                ViewManager()
                    .environmentObject(document)
            } else {
                Text("Select a node to view details")
            }
        }
        .environmentObject(document.appState)
        .onAppear {
            document.appState.load(document: document)
        }
    }
}
